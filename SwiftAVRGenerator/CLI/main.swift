//
//  main.swift
//  SwiftAVRGenerator
//
//  Created by Friso De Backer on 02/03/2026.
//

import Foundation
import SwiftAVRGenerator
import SwiftARMGenerator

func projectRoot() -> URL {
    let binary = URL(fileURLWithPath: CommandLine.arguments[0]).standardized
    // Try to find the project root by walking up until we find the HALGEN package
    var candidate = binary.deletingLastPathComponent()
    for _ in 0..<10 {
        let probe = candidate.appendingPathComponent("Package.swift")
        if FileManager.default.fileExists(atPath: probe.path) {
            return candidate
        }
        candidate = candidate.deletingLastPathComponent()
    }
    // Fallback: current working directory
    return URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
}

// ARM generation is a subcommand so existing AVR invocations are unchanged:
//   halgen arm [--input <path>] [--output <path>]
if CommandLine.arguments.count > 1, CommandLine.arguments[1] == "arm" {
    runARMCommand(arguments: Array(CommandLine.arguments.dropFirst(2)))
    exit(0)
}

var generateAll = false
var outputOverride: URL? = nil
var inferValueTypes = false

var args = CommandLine.arguments.dropFirst()
var argsIterator = args.makeIterator()

while let arg = argsIterator.next() {
    switch arg {
    case "--all":
        generateAll = true
    case "--output":
        if let path = argsIterator.next() {
            outputOverride = URL(fileURLWithPath: path, isDirectory: true)
        } else {
            fputs("error: --output requires a path argument\n", stderr)
            exit(1)
        }
    case "--infer-value-types":
        inferValueTypes = true
    case "--help", "-h":
        print("""
        Usage: halgen [--all] [--output <path>] [--infer-value-types]

          --all                  Generate for all chips in atdf/
                                 (default: ATmega328P only)
          --output <path>        Output directory
                                 (default: <project>/Output/)
          --infer-value-types    Infer Bool/UInt8 from bitfield width
                                 (default: off, requires explicit valueType in docs)

        ARM (CMSIS-SVD) generation:
          halgen arm [--input <path>] [--output <path>]
                                 Generate from the SVD files in svds/
                                 (run 'halgen arm --help' for details)
        """)
        exit(0)
    default:
        fputs("error: unknown argument '\(arg)'\n", stderr)
        exit(1)
    }
}

let root = projectRoot()
let docsURL = root.appendingPathComponent("docs", isDirectory: true)
let archURL = root.appendingPathComponent("atdf", isDirectory: true)
let outputURL = outputOverride ?? root.appendingPathComponent("Output", isDirectory: true)

let atdfURLs: [URL]

if generateAll {
    do {
        let contents = try FileManager.default.contentsOfDirectory(
            at: archURL,
            includingPropertiesForKeys: nil,
            options: .skipsHiddenFiles
        )
        atdfURLs = contents
            .filter { $0.pathExtension.lowercased() == "atdf" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    } catch {
        fputs("error: could not read atdf/ directory at \(archURL.path): \(error)\n", stderr)
        exit(1)
    }
} else {
    let defaultATDF = archURL.appendingPathComponent("ATmega328P.atdf")
    guard FileManager.default.fileExists(atPath: defaultATDF.path) else {
        fputs("error: default ATDF not found at \(defaultATDF.path)\n", stderr)
        exit(1)
    }
    atdfURLs = [defaultATDF]
}

guard FileManager.default.fileExists(atPath: docsURL.path) else {
    fputs("error: docs/ directory not found at \(docsURL.path)\n", stderr)
    exit(1)
}

print("Project root : \(root.path)")
print("Docs dir     : \(docsURL.path)")
print("Output dir   : \(outputURL.path)")
print("Chips        : \(atdfURLs.map { $0.deletingPathExtension().lastPathComponent }.joined(separator: ", "))")
print()

exportAll(fromURLs: atdfURLs, toURL: outputURL, docURL: docsURL, inferValueTypes: inferValueTypes)

print()
print("Done. Output written to: \(outputURL.path)")
