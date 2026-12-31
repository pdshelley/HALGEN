//
//  NamingDictionary.swift
//  SwiftARMGenerator
//
//  Shared naming dictionary: maps common datasheet tokens to readable Swift
//  names across chips and families. Used by the generated-only tier, where no
//  per-chip supplemental documentation is loaded.
//

import Foundation

struct NamingDictionary: Decodable {
    struct RegisterEntry: Decodable {
        let peripheral: String?
        let names: [String]
        let variableName: String
    }

    struct BitfieldEntry: Decodable {
        let peripheral: String?
        let register: String?
        let names: [String]
        let variableName: String
    }

    let registers: [RegisterEntry]
    let bitfields: [BitfieldEntry]

    static func load(from url: URL) throws -> NamingDictionary {
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(NamingDictionary.self, from: data)
    }

    /// Most specific match wins: peripheral + register, then register, then the bare token.
    func registerName(for register: SVDRegister, peripheral: SVDPeripheral?) -> String? {
        let candidates = [register.name, register.displayName].compactMap { $0 }
        if let peripheral {
            for entry in registers where entry.peripheral == peripheral.name || (peripheral.groupName != nil && entry.peripheral == peripheral.groupName) {
                if entry.names.contains(where: { candidates.contains($0) }) {
                    return entry.variableName
                }
            }
        }
        for entry in registers where entry.peripheral == nil {
            if entry.names.contains(where: { candidates.contains($0) }) {
                return entry.variableName
            }
        }
        return nil
    }

    func bitfieldName(for field: SVDField, register: SVDRegister?, peripheral: SVDPeripheral?) -> String? {
        let token = field.name
        let registerNames = register.map { [$0.name, $0.displayName].compactMap { $0 } } ?? []

        func registerMatches(_ entry: BitfieldEntry) -> Bool {
            guard let wanted = entry.register else { return true }
            return registerNames.contains(wanted) || registerNames.contains(wanted.trimmingCharacters(in: CharacterSet(charactersIn: "_")))
        }

        if let peripheral {
            for entry in bitfields where entry.peripheral != nil && (entry.peripheral == peripheral.name || entry.peripheral == peripheral.groupName) {
                if entry.names.contains(token) && registerMatches(entry) {
                    return entry.variableName
                }
            }
        }
        if register != nil {
            for entry in bitfields where entry.peripheral == nil && entry.register != nil {
                if entry.names.contains(token) && registerMatches(entry) {
                    return entry.variableName
                }
            }
        }
        for entry in bitfields where entry.peripheral == nil && entry.register == nil {
            if entry.names.contains(token) {
                return entry.variableName
            }
        }
        return nil
    }
}

/// Collects what happened during one chip's generation, for the per-chip report.
final class GenerationReportRecorder {
    struct NameEntry: Hashable {
        let kind: String
        let key: String
        let svdName: String
        let variableName: String
        let source: String
    }

    struct CollisionEntry {
        let file: String
        let scope: String
        let originalName: String
        let newName: String
        let register: String?
    }

    var tier = "curated"
    var vendorFile = ""
    var patchFile: String?
    var patches: [SVDPatchApplication] = []
    var dictionaryFile: String?
    var names: [NameEntry] = []
    var collisions: [CollisionEntry] = []

    func record(kind: String, key: String, svdName: String, variableName: String, source: String) {
        let entry = NameEntry(kind: kind, key: key, svdName: svdName, variableName: variableName, source: source)
        if names.contains(entry) == false {
            names.append(entry)
        }
    }
}
