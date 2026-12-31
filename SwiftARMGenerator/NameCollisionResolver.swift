//
//  NameCollisionResolver.swift
//  SwiftARMGenerator
//
//  Automatic name-collision resolution for generated ARM output.
//

import Foundation

/// Renames generated members that are declared more than once in the same type.
///
/// Some ARM generators emit every register and bitfield of a peripheral as a
/// flat `static var` in one struct. Without supplemental names, fields that
/// share a datasheet name in different registers (for example PM `ckrdy` in
/// INTENCLR, INTENSET and INTFLAG, or GCLK `id`) collide and the output does
/// not compile.
///
/// Rule: if a name is declared more than once in the same type (or extension),
/// every declaration of that name becomes `<register><Name>`, where
/// `<register>` is the lowerCamel name of the register whose section the
/// declaration is in (from the `// MARK: - REGISTER - ...` comment that starts
/// the section). A single declaration keeps its name. If the prefixed name is
/// still taken, a numeric suffix is added. Only the declaration is renamed;
/// generated field accessors read their parent register, not sibling fields.
enum NameCollisionResolver {
    struct Result {
        let content: String
        let collisions: [GenerationReportRecorder.CollisionEntry]
    }

    private struct Declaration {
        let lineIndex: Int
        let name: String
        let scope: Int
        let register: String?
    }

    static func resolve(content: String, fileName: String) -> Result {
        var lines = content.components(separatedBy: "\n")

        struct TypeScope {
            let indent: Int
            let name: String
            let start: Int
            var end: Int
        }

        let typeRegex = try! NSRegularExpression(pattern: #"^(\s*)(?:public |private |internal |fileprivate )?(struct|enum|extension)\s+([A-Za-z_][A-Za-z0-9_.]*)"#)
        let declRegex = try! NSRegularExpression(pattern: #"^(\s*)(?:@[A-Za-z_]+(?:\([^)]*\))?\s+)*(?:public |private |internal |fileprivate )?(static (?:var|let|func)|typealias)\s+([A-Za-z_][A-Za-z0-9_]*)"#)
        let caseRegex = try! NSRegularExpression(pattern: #"^(\s*)(?:indirect\s+)?case\s+([A-Za-z_][A-Za-z0-9_]*)"#)
        let markRegex = try! NSRegularExpression(pattern: #"^\s*// MARK: - ([A-Za-z_][A-Za-z0-9_%\[\]]*)\s+[-–]"#)

        func match(_ regex: NSRegularExpression, _ line: String) -> [String]? {
            let range = NSRange(line.startIndex..<line.endIndex, in: line)
            guard let m = regex.firstMatch(in: line, range: range) else { return nil }
            return (0..<m.numberOfRanges).map { i in
                guard let r = Range(m.range(at: i), in: line) else { return "" }
                return String(line[r])
            }
        }

        func indent(_ line: String) -> Int {
            line.prefix { $0 == " " }.count
        }

        var scopes: [TypeScope] = []
        for (i, line) in lines.enumerated() {
            guard let m = match(typeRegex, line) else { continue }
            let ind = m[1].count
            var end = lines.count
            var j = i + 1
            while j < lines.count {
                if lines[j].trimmingCharacters(in: .whitespaces) == "}", indent(lines[j]) == ind {
                    end = j
                    break
                }
                j += 1
            }
            scopes.append(TypeScope(indent: ind, name: m[3], start: i, end: end))
        }

        func owner(of lineIndex: Int, indent ind: Int) -> Int {
            var best = -1
            for (k, scope) in scopes.enumerated() where scope.start < lineIndex && lineIndex < scope.end && scope.indent < ind {
                if best == -1 || scope.indent > scopes[best].indent {
                    best = k
                }
            }
            return best
        }

        var declarations: [Declaration] = []
        var currentRegister: [Int: String] = [:]

        for (i, line) in lines.enumerated() {
            if let m = match(markRegex, line) {
                let ind = indent(line)
                currentRegister[owner(of: i, indent: ind)] = m[1]
                continue
            }

            var name: String?
            if let m = match(declRegex, line) {
                name = m[3]
            } else if let m = match(caseRegex, line) {
                name = m[2]
            }
            guard let declaredName = name else { continue }

            let scope = owner(of: i, indent: indent(line))
            declarations.append(Declaration(
                lineIndex: i,
                name: declaredName,
                scope: scope,
                register: currentRegister[scope]
            ))
        }

        var groups: [String: [Declaration]] = [:]
        for declaration in declarations {
            groups["\(declaration.scope)|\(declaration.name)", default: []].append(declaration)
        }

        var collisions: [GenerationReportRecorder.CollisionEntry] = []

        for key in groups.keys.sorted() {
            guard let group = groups[key], group.count > 1 else { continue }
            let scope = group[0].scope
            var taken = Set(declarations.filter { $0.scope == scope }.map { $0.name })

            for declaration in group {
                let scopeName = scope >= 0 ? scopes[scope].name : "<file>"
                guard let register = declaration.register else {
                    collisions.append(.init(
                        file: fileName,
                        scope: scopeName,
                        originalName: declaration.name,
                        newName: declaration.name,
                        register: nil
                    ))
                    continue
                }

                let prefix = lowerCamel(register)
                let base = prefix + upperCamel(declaration.name)
                var candidate = base
                var suffix = 2
                while taken.contains(candidate) {
                    candidate = "\(base)\(suffix)"
                    suffix += 1
                }
                taken.insert(candidate)

                let line = lines[declaration.lineIndex]
                if let range = declarationRange(in: line, name: declaration.name) {
                    lines[declaration.lineIndex] = line.replacingCharacters(in: range, with: candidate)
                }

                collisions.append(.init(
                    file: fileName,
                    scope: scopeName,
                    originalName: declaration.name,
                    newName: candidate,
                    register: register
                ))
            }
        }

        return Result(content: lines.joined(separator: "\n"), collisions: collisions)
    }

    /// Range of the declared identifier, which is the last occurrence of the name
    /// before a ':' , '(' or end of the declaration.
    private static func declarationRange(in line: String, name: String) -> Range<String.Index>? {
        var searchStart = line.startIndex
        var found: Range<String.Index>?
        while let range = line.range(of: name, range: searchStart..<line.endIndex) {
            let before = range.lowerBound == line.startIndex ? " " : line[line.index(before: range.lowerBound)]
            let after = range.upperBound == line.endIndex ? " " : line[range.upperBound]
            let boundaryBefore = !(before.isLetter || before.isNumber || before == "_")
            let boundaryAfter = !(after.isLetter || after.isNumber || after == "_")
            if boundaryBefore && boundaryAfter {
                found = range
            }
            searchStart = range.upperBound
        }
        return found
    }

    static func lowerCamel(_ raw: String) -> String {
        let cleaned = raw.replacingOccurrences(of: "%s", with: "").replacingOccurrences(of: "[%s]", with: "")
        let parts = cleaned.split(whereSeparator: { $0 == "_" || $0 == "[" || $0 == "]" }).map(String.init).filter { $0.isEmpty == false }
        guard let first = parts.first else { return "" }
        return first.lowercased() + parts.dropFirst().map { upperCamel($0) }.joined()
    }

    static func upperCamel(_ raw: String) -> String {
        guard let first = raw.first else { return raw }
        return first.uppercased() + raw.dropFirst()
    }
}

enum GenerationReportWriter {
    static func write(
        recorder: GenerationReportRecorder,
        device: SVDDevice,
        outputDirectory: URL
    ) throws -> URL {
        func entries(_ source: String) -> [[String: String]] {
            recorder.names
                .filter { $0.source == source }
                .sorted { ($0.kind, $0.key) < ($1.kind, $1.key) }
                .map { ["kind": $0.kind, "key": $0.key, "svdName": $0.svdName, "variableName": $0.variableName] }
        }

        let report: [String: Any] = [
            "device": device.name,
            "tier": recorder.tier,
            "vendorFile": recorder.vendorFile,
            "patches": [
                "file": (recorder.patchFile as Any?) ?? NSNull(),
                "applied": recorder.patches.map { patch -> [String: Any] in
                    [
                        "path": patch.path,
                        "operations": patch.operations,
                        "target": patch.target,
                        "reason": (patch.reason as Any?) ?? NSNull()
                    ]
                }
            ],
            "namingDictionary": recorder.dictionaryFile ?? NSNull(),
            "names": [
                "supplemental": entries("supplemental"),
                "general": entries("general"),
                "dictionary": entries("dictionary"),
                "raw": entries("raw")
            ],
            "collisionsResolved": recorder.collisions.map { collision -> [String: Any] in
                [
                    "file": collision.file,
                    "scope": collision.scope,
                    "originalName": collision.originalName,
                    "newName": collision.newName,
                    "register": (collision.register as Any?) ?? NSNull()
                ]
            }
        ]

        let data = try JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
        try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
        let url = outputDirectory.appendingPathComponent("\(device.name).generation-report.json")
        try data.write(to: url, options: .atomic)
        return url
    }
}
