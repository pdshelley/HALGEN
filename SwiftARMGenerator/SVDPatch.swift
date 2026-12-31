//
//  SVDPatch.swift
//  SwiftARMGenerator
//
//  Vendor -> patch -> supplemental pipeline: declarative corrections applied to
//  a pinned vendor SVD before it is decoded. The vendor file on disk is never
//  modified.
//

import Foundation

/// A declarative patch file for one SVD device (JSON, svdtools-style).
///
/// Example:
///
///     {
///       "format": "halgen-svd-patch",
///       "version": 1,
///       "device": "ATSAMD21E18A",
///       "patches": [
///         { "path": "SERCOM0.CTRLA.SWRST", "set": { "access": "read-write" }, "reason": "..." },
///         { "path": "PM.RCAUSE", "set": { "size": "8" } },
///         { "path": "PM.RCAUSE", "addField": { "name": "X", "bitOffset": 7, "bitWidth": 1 } },
///         { "path": "PM.OLDREG", "delete": true }
///       ]
///     }
///
/// Paths are dot-separated SVD names: `PERIPHERAL`, `PERIPHERAL.REGISTER`,
/// `PERIPHERAL.REGISTER.FIELD`, or with clusters
/// `PERIPHERAL.CLUSTER[.CLUSTER...].REGISTER[.FIELD]`. A peripheral declared
/// with `derivedFrom` is patched through the peripheral it derives from, so a
/// patch on SERCOM0 also applies to SERCOM1-3. Every operation must apply;
/// otherwise generation fails.
struct SVDPatchFile: Decodable {
    let format: String
    let version: Int
    let device: String
    let patches: [SVDPatchOperation]
}

struct SVDPatchOperation: Decodable {
    let path: String
    let set: [String: String]?
    let setAttributes: [String: String]?
    let addField: SVDPatchNewField?
    let delete: Bool?
    let reason: String?

    var operationNames: [String] {
        var names: [String] = []
        if set != nil { names.append("set") }
        if setAttributes != nil { names.append("setAttributes") }
        if addField != nil { names.append("addField") }
        if delete == true { names.append("delete") }
        return names
    }
}

struct SVDPatchNewField: Decodable {
    let name: String
    let description: String?
    let bitOffset: Int
    let bitWidth: Int
    let access: String?
}

struct SVDPatchApplication {
    let path: String
    let operations: [String]
    let target: String
    let reason: String?
}

enum SVDPatchError: Error, LocalizedError {
    case invalidPatchFile(String, String)
    case unsupportedFormat(String, String)
    case deviceMismatch(file: String, expected: String, actual: String)
    case unapplied(file: String, path: String, reason: String)

    var errorDescription: String? {
        switch self {
        case let .invalidPatchFile(file, message):
            return "patch file \(file) could not be read: \(message)"
        case let .unsupportedFormat(file, detail):
            return "patch file \(file) has unsupported \(detail)"
        case let .deviceMismatch(file, expected, actual):
            return "patch file \(file) is for device \(expected) but the SVD describes \(actual)"
        case let .unapplied(file, path, reason):
            return "patch \(path) in \(file) did not apply: \(reason)"
        }
    }
}

enum SVDPatcher {
    static let formatName = "halgen-svd-patch"
    static let supportedVersion = 1

    /// Child elements that a `set` operation may change, per element kind.
    static let settableChildren: [String: Set<String>] = [
        "peripheral": ["description", "baseAddress"],
        "cluster": ["description", "addressOffset"],
        "register": ["description", "addressOffset", "size", "access", "resetValue", "resetMask", "modifiedWriteValues", "readAction"],
        "field": ["description", "bitOffset", "bitWidth", "access", "modifiedWriteValues", "readAction"]
    ]

    /// Loads `<patchDirectory>/<device>.json` if it exists. Returns nil when there is no patch file.
    static func loadPatchFile(device: String, patchDirectory: URL) throws -> (url: URL, file: SVDPatchFile)? {
        let url = patchDirectory.appendingPathComponent("\(device).json")
        guard FileManager.default.fileExists(atPath: url.path) else {
            return nil
        }

        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            throw SVDPatchError.invalidPatchFile(url.lastPathComponent, error.localizedDescription)
        }

        let file: SVDPatchFile
        do {
            file = try JSONDecoder().decode(SVDPatchFile.self, from: data)
        } catch {
            throw SVDPatchError.invalidPatchFile(url.lastPathComponent, String(describing: error))
        }

        guard file.format == formatName else {
            throw SVDPatchError.unsupportedFormat(url.lastPathComponent, "format '\(file.format)' (expected '\(formatName)')")
        }
        guard file.version == supportedVersion else {
            throw SVDPatchError.unsupportedFormat(url.lastPathComponent, "version \(file.version) (expected \(supportedVersion))")
        }
        guard file.device == device else {
            throw SVDPatchError.deviceMismatch(file: url.lastPathComponent, expected: file.device, actual: device)
        }

        return (url, file)
    }

    /// Applies the patch file for `device` to the SVD XML. Returns the patched XML
    /// and the list of applied operations. Throws if any operation does not apply.
    static func apply(svdData: Data, device: String, patchDirectory: URL) throws -> (data: Data, fileName: String?, applied: [SVDPatchApplication]) {
        guard let loaded = try loadPatchFile(device: device, patchDirectory: patchDirectory) else {
            return (svdData, nil, [])
        }

        let fileName = loaded.url.lastPathComponent
        let document: XMLDocument
        do {
            document = try XMLDocument(data: svdData, options: [.nodePreserveAll])
        } catch {
            throw SVDPatchError.invalidPatchFile(fileName, "SVD XML could not be parsed: \(error.localizedDescription)")
        }

        guard let root = document.rootElement(), let peripherals = child(root, "peripherals") else {
            throw SVDPatchError.invalidPatchFile(fileName, "SVD has no <peripherals> element")
        }

        var applied: [SVDPatchApplication] = []

        for operation in loaded.file.patches {
            let names = operation.operationNames
            guard names.isEmpty == false else {
                throw SVDPatchError.unapplied(file: fileName, path: operation.path, reason: "operation has no set, setAttributes, addField or delete")
            }
            if operation.delete == false {
                throw SVDPatchError.unapplied(file: fileName, path: operation.path, reason: "\"delete\" must be true")
            }
            if operation.delete == true && names.count > 1 {
                throw SVDPatchError.unapplied(file: fileName, path: operation.path, reason: "\"delete\" cannot be combined with other operations")
            }

            let resolved = try resolve(path: operation.path, peripherals: peripherals, fileName: fileName)
            let kind = resolved.element.name ?? ""
            var notes: [String] = [resolved.target]

            if operation.delete == true {
                guard kind != "peripheral" else {
                    throw SVDPatchError.unapplied(file: fileName, path: operation.path, reason: "deleting a peripheral is not supported")
                }
                resolved.element.detach()
            }

            if let set = operation.set {
                guard let allowed = settableChildren[kind] else {
                    throw SVDPatchError.unapplied(file: fileName, path: operation.path, reason: "cannot set values on <\(kind)>")
                }
                for key in set.keys.sorted() {
                    guard allowed.contains(key) else {
                        throw SVDPatchError.unapplied(file: fileName, path: operation.path, reason: "'\(key)' is not a settable <\(kind)> element (allowed: \(allowed.sorted().joined(separator: ", ")))")
                    }
                    let value = set[key] ?? ""
                    if let existing = child(resolved.element, key) {
                        existing.stringValue = value
                    } else {
                        resolved.element.addChild(XMLElement(name: key, stringValue: value))
                    }
                }
            }

            if let attributes = operation.setAttributes {
                for key in attributes.keys.sorted() {
                    let value = attributes[key] ?? ""
                    if let existing = resolved.element.attribute(forName: key) {
                        existing.stringValue = value
                    } else if let attribute = XMLNode.attribute(withName: key, stringValue: value) as? XMLNode {
                        resolved.element.addAttribute(attribute)
                    }
                }
            }

            if let newField = operation.addField {
                guard kind == "register" else {
                    throw SVDPatchError.unapplied(file: fileName, path: operation.path, reason: "addField needs a register path, but \(resolved.target) is a <\(kind)>")
                }
                let fields: XMLElement
                if let existing = child(resolved.element, "fields") {
                    fields = existing
                } else {
                    fields = XMLElement(name: "fields")
                    resolved.element.addChild(fields)
                }
                let duplicate = elements(fields, "field").contains { child($0, "name")?.stringValue == newField.name }
                guard duplicate == false else {
                    throw SVDPatchError.unapplied(file: fileName, path: operation.path, reason: "field \(newField.name) already exists in \(resolved.target)")
                }
                let field = XMLElement(name: "field")
                field.addChild(XMLElement(name: "name", stringValue: newField.name))
                if let description = newField.description {
                    field.addChild(XMLElement(name: "description", stringValue: description))
                }
                field.addChild(XMLElement(name: "bitOffset", stringValue: String(newField.bitOffset)))
                field.addChild(XMLElement(name: "bitWidth", stringValue: String(newField.bitWidth)))
                if let access = newField.access {
                    field.addChild(XMLElement(name: "access", stringValue: access))
                }
                fields.addChild(field)
            }

            applied.append(SVDPatchApplication(
                path: operation.path,
                operations: names,
                target: notes.joined(),
                reason: operation.reason
            ))
        }

        return (document.xmlData(options: [.nodePreserveAll]), fileName, applied)
    }

    // MARK: - Path resolution

    private static func resolve(path: String, peripherals: XMLElement, fileName: String) throws -> (element: XMLElement, target: String) {
        let parts = path.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
        guard parts.isEmpty == false, parts.allSatisfy({ $0.isEmpty == false }) else {
            throw SVDPatchError.unapplied(file: fileName, path: path, reason: "empty path")
        }

        guard var current = named(elements(peripherals, "peripheral"), parts[0]) else {
            throw SVDPatchError.unapplied(file: fileName, path: path, reason: "peripheral \(parts[0]) not found")
        }
        var target = current.1

        // Follow derivedFrom for the register tree.
        var container = current.0
        var hops = 0
        while child(container, "registers") == nil,
              let base = container.attribute(forName: "derivedFrom")?.stringValue,
              hops < 8 {
            guard let found = named(elements(peripherals, "peripheral"), base) else {
                throw SVDPatchError.unapplied(file: fileName, path: path, reason: "peripheral \(target) derives from missing peripheral \(base)")
            }
            container = found.0
            target += " (via \(found.1))"
            hops += 1
        }

        var index = 1
        var kind = "peripheral"

        // Optional clusters.
        while index < parts.count {
            let clusters = registerContainer(container).map { elements($0, "cluster") } ?? []
            guard let cluster = named(clusters, parts[index]) else {
                break
            }
            container = cluster.0
            target += ".\(cluster.1)"
            kind = "cluster"
            index += 1
        }

        if index == parts.count {
            return (current.0, target)
        }

        let registers = registerContainer(container).map { elements($0, "register") } ?? []
        guard let register = named(registers, parts[index]) else {
            throw SVDPatchError.unapplied(file: fileName, path: path, reason: "register or cluster \(parts[index]) not found in \(target)")
        }
        current = register
        target += ".\(register.1)"
        kind = "register"
        index += 1

        if index < parts.count {
            let fields = child(register.0, "fields").map { elements($0, "field") } ?? []
            guard let field = named(fields, parts[index]) else {
                throw SVDPatchError.unapplied(file: fileName, path: path, reason: "field \(parts[index]) not found in \(target)")
            }
            current = field
            target += ".\(field.1)"
            kind = "field"
            index += 1
        }

        guard index == parts.count else {
            throw SVDPatchError.unapplied(file: fileName, path: path, reason: "path continues past field \(target)")
        }

        _ = kind
        return (current.0, target)
    }

    /// Finds an element by exact <name>, or by an SVD dim pattern such as
    /// `PMUX%s` or `PMUX[%s]` matching `PMUX0`. Fails on ambiguity.
    private static func named(_ candidates: [XMLElement], _ name: String) -> (XMLElement, String)? {
        let exact = candidates.filter { child($0, "name")?.stringValue == name }
        if exact.count == 1, let element = exact.first {
            return (element, name)
        }
        if exact.count > 1 {
            return nil
        }

        let patterned = candidates.filter { candidate in
            guard let pattern = child(candidate, "name")?.stringValue, pattern.contains("%s") else {
                return false
            }
            let pieces = pattern.components(separatedBy: "%s").map { NSRegularExpression.escapedPattern(for: $0) }
            let regex = "^" + pieces.joined(separator: "[A-Za-z0-9]+") + "$"
            return name.range(of: regex, options: .regularExpression) != nil
        }

        guard patterned.count == 1, let element = patterned.first else {
            return nil
        }
        return (element, child(element, "name")?.stringValue ?? name)
    }

    /// Peripherals wrap registers and clusters in <registers>; clusters may hold
    /// <register> and nested <cluster> elements directly.
    private static func registerContainer(_ element: XMLElement) -> XMLElement? {
        if let registers = child(element, "registers") {
            return registers
        }
        if element.name == "cluster" {
            return element
        }
        return nil
    }

    private static func child(_ element: XMLElement, _ name: String) -> XMLElement? {
        elements(element, name).first
    }

    private static func elements(_ element: XMLElement, _ name: String) -> [XMLElement] {
        (element.children ?? []).compactMap { $0 as? XMLElement }.filter { $0.name == name }
    }
}
