//
//  ARMCommand.swift
//  SwiftARMGenerator
//
//  Created by Friso De Backer on 02/03/2026.
//
//  Imported from frisodebacker/HALGEN-ARM (feature/refactoring, a856b14),
//  CLI/main.swift, by Friso De Backer. Adapted for the unified `halgen` CLI:
//  the top-level entry point became runARMCommand(arguments:), the project root
//  is found via Package.swift, and ARM docs live in docs/arm/ and SVDs in svds/.
//

import Foundation

struct CLIOptions {
    var input: URL?
    var output: URL?
    var generateAll = false
    var inferValueTypes = false
    var showHelp = false
    var generatedOnly = false
}

enum CLIError: Error {
    case missingValue(flag: String)
    case unknownArgument(String)
    case inputNotFound(String)
    case noSVDFilesFound(String)
    case namingDictionaryMissing(String)

    var message: String {
        switch self {
        case let .missingValue(flag):
            return "error: \(flag) requires a path argument"
        case let .unknownArgument(argument):
            return "error: unknown argument '\(argument)'"
        case let .inputNotFound(path):
            return "error: input path not found at \(path)"
        case let .noSVDFilesFound(path):
            return "error: no .svd files found at \(path)"
        case let .namingDictionaryMissing(path):
            return "error: naming dictionary not found at \(path)"
        }
    }
}

struct DecodedSVDFile {
    let url: URL
    let device: SVDDevice
    var patchFile: String? = nil
    var patches: [SVDPatchApplication] = []
}

func projectRoot() -> URL {
    let binary = URL(fileURLWithPath: CommandLine.arguments[0]).standardized
    var candidate = binary.deletingLastPathComponent()

    for _ in 0..<10 {
        let project = candidate.appendingPathComponent("Package.swift")
        if FileManager.default.fileExists(atPath: project.path) {
            return candidate
        }

        candidate = candidate.deletingLastPathComponent()
    }

    return URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
}

func printUsage(executableName: String) {
    print(
        """
        Usage: \(executableName) arm [--input <path>] [--output <path>] [--all] [--infer-value-types]

          --input <path>         SVD file or directory to decode
                                 (default: <project>/svds/)
          --output <path>        Output directory for generated Swift files
                                 (default: <project>/Output/)
          --all                  Legacy compatibility flag, currently a no-op
          --infer-value-types    Legacy compatibility flag, currently a no-op
          --generated-only       Generated-only tier: ignore the per-chip docs JSON,
                                 name members from docs/naming.json, and resolve
                                 name collisions automatically
          --help, -h             Show this help message

        Data pipeline:
          svds/<Device>.svd (pinned vendor file)
            -> patches/<Device>.json (optional corrections; a patch that does not apply fails)
            -> docs/arm/<Device>.json + docs/arm/general.json (supplemental names, curated tier)
               or docs/naming.json (shared naming dictionary, generated-only tier)
          Each device also gets <output>/<Device>.generation-report.json.

        Status:
          HALGEN decodes CMSIS-SVD input and emits selected peripheral Swift files.
        """
    )
}

func parseArguments(_ arguments: [String]) throws -> CLIOptions {
    var options = CLIOptions()
    var iterator = arguments.makeIterator()

    while let argument = iterator.next() {
        switch argument {
        case "--input":
            guard let path = iterator.next() else {
                throw CLIError.missingValue(flag: "--input")
            }

            options.input = URL(fileURLWithPath: path)
        case "--output":
            guard let path = iterator.next() else {
                throw CLIError.missingValue(flag: "--output")
            }

            options.output = URL(fileURLWithPath: path, isDirectory: true)
        case "--all":
            options.generateAll = true
        case "--infer-value-types":
            options.inferValueTypes = true
        case "--generated-only":
            options.generatedOnly = true
        case "--help", "-h":
            options.showHelp = true
        default:
            throw CLIError.unknownArgument(argument)
        }
    }

    if let input = options.input, !FileManager.default.fileExists(atPath: input.path) {
        throw CLIError.inputNotFound(input.path)
    }

    return options
}

func collectSVDURLs(from url: URL) throws -> [URL] {
    var isDirectory: ObjCBool = false
    guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) else {
        throw CLIError.inputNotFound(url.path)
    }

    if isDirectory.boolValue == false {
        guard url.pathExtension.lowercased() == "svd" else {
            throw CLIError.noSVDFilesFound(url.path)
        }

        return [url]
    }

    guard let enumerator = FileManager.default.enumerator(
        at: url,
        includingPropertiesForKeys: [.isRegularFileKey],
        options: [.skipsHiddenFiles]
    ) else {
        throw CLIError.noSVDFilesFound(url.path)
    }

    var svdURLs: [URL] = []

    for case let fileURL as URL in enumerator {
        guard fileURL.pathExtension.lowercased() == "svd" else {
            continue
        }

        svdURLs.append(fileURL)
    }

    svdURLs.sort { $0.path < $1.path }

    guard svdURLs.isEmpty == false else {
        throw CLIError.noSVDFilesFound(url.path)
    }

    return svdURLs
}

func decodeSVDs(at urls: [URL], patchDirectory: URL) throws -> [DecodedSVDFile] {
    let decoder = SVDDecoder()

    return try urls.map { url in
        let vendorData = try Data(contentsOf: url)
        let vendorDevice = try decoder.decode(data: vendorData)
        let patched = try SVDPatcher.apply(
            svdData: vendorData,
            device: vendorDevice.name,
            patchDirectory: patchDirectory
        )
        let device = patched.applied.isEmpty ? vendorDevice : try decoder.decode(data: patched.data)
        return DecodedSVDFile(url: url, device: device, patchFile: patched.fileName, patches: patched.applied)
    }
}

func printReport(for generatedOutputs: [GeneratedDeviceOutput], inputURL: URL, outputURL: URL, options: CLIOptions, root: URL) {
    print("Project root : \(root.path)")
    print("Input path   : \(inputURL.path)")
    print("Output dir   : \(outputURL.path)")

    if options.generateAll || options.inferValueTypes {
        print("Compatibility: accepted legacy AVR flags for transition cleanup")
    }

    print()

    for generatedOutput in generatedOutputs {
        let device = generatedOutput.device
        print("Decoded \(generatedOutput.url.lastPathComponent)")
        print("  Device      : \(device.name)")

        if let cpuName = device.cpu?.name {
            print("  CPU         : \(cpuName)")
        }

        print("  Peripherals : \(device.peripheralCount)")
        print("  Interrupts  : \(device.interruptCount)")
        print("  Registers   : \(device.registerCount)")
        print("  Clusters    : \(device.clusterCount)")
        print("  Fields      : \(device.fieldCount)")
        print("  Generated   : \(generatedOutput.files.count)")

        for file in generatedOutput.files {
            print("    \(generatedOutput.relativePath(for: file))")
        }

        print()
    }

    let totals = generatedOutputs.reduce(into: (files: 0, peripherals: 0, interrupts: 0, registers: 0, clusters: 0, fields: 0, generatedFiles: 0)) { totals, generatedOutput in
        totals.files += 1
        totals.peripherals += generatedOutput.device.peripheralCount
        totals.interrupts += generatedOutput.device.interruptCount
        totals.registers += generatedOutput.device.registerCount
        totals.clusters += generatedOutput.device.clusterCount
        totals.fields += generatedOutput.device.fieldCount
        totals.generatedFiles += generatedOutput.files.count
    }

    if generatedOutputs.count > 1 {
        print("Totals")
        print("  Files       : \(totals.files)")
        print("  Peripherals : \(totals.peripherals)")
        print("  Interrupts  : \(totals.interrupts)")
        print("  Registers   : \(totals.registers)")
        print("  Clusters    : \(totals.clusters)")
        print("  Fields      : \(totals.fields)")
        print("  Generated   : \(totals.generatedFiles)")
    } else if let generatedOutput = generatedOutputs.first {
        print("Generated \(generatedOutput.files.count) Swift file(s) for \(generatedOutput.device.name).")
    } else {
        print("No devices were decoded.")
    }
}

func generateOutputs(from decodedFiles: [DecodedSVDFile], options: CLIOptions, root: URL) throws -> [GeneratedDeviceOutput] {
    var generator = SVDCodeGenerator(
        documentationDirectory: root.appendingPathComponent("docs/arm", isDirectory: true)
    )
    generator.generatedOnly = options.generatedOnly

    let dictionaryURL = root.appendingPathComponent("docs/naming.json")
    if options.generatedOnly {
        guard FileManager.default.fileExists(atPath: dictionaryURL.path) else {
            throw CLIError.namingDictionaryMissing(dictionaryURL.path)
        }
        generator.namingDictionary = try NamingDictionary.load(from: dictionaryURL)
    }

    return try decodedFiles.map { decodedFile in
        var output = try generator.generate(for: decodedFile)
        output.report?.vendorFile = decodedFile.url.lastPathComponent
        output.report?.patchFile = decodedFile.patchFile
        output.report?.patches = decodedFile.patches
        output.report?.dictionaryFile = options.generatedOnly ? "docs/naming.json" : nil
        return output
    }
}

func writeReports(_ generatedOutputs: [GeneratedDeviceOutput], to outputURL: URL) throws -> [URL] {
    try generatedOutputs.compactMap { generatedOutput in
        guard let report = generatedOutput.report else { return nil }
        return try GenerationReportWriter.write(recorder: report, device: generatedOutput.device, outputDirectory: outputURL)
    }
}

func exportOutputs(_ generatedOutputs: [GeneratedDeviceOutput], to outputURL: URL) throws {
    for generatedOutput in generatedOutputs {
        try exportGeneratedOutput(generatedOutput, to: outputURL)
    }
}

/// Entry point for `halgen arm ...`. `arguments` excludes the `arm` subcommand.
public func runARMCommand(arguments: [String]) {
    do {
        let options = try parseArguments(arguments)

        if options.showHelp {
            printUsage(executableName: URL(fileURLWithPath: CommandLine.arguments[0]).lastPathComponent)
            exit(0)
        }

        let root = projectRoot()
        let inputURL = options.input ?? root.appendingPathComponent("svds", isDirectory: true)
        let outputURL = options.output ?? root.appendingPathComponent("Output", isDirectory: true)
        let svdURLs = try collectSVDURLs(from: inputURL)
        let decodedFiles = try decodeSVDs(at: svdURLs, patchDirectory: root.appendingPathComponent("patches", isDirectory: true))
        let generatedOutputs = try generateOutputs(from: decodedFiles, options: options, root: root)

        try exportOutputs(generatedOutputs, to: outputURL)
        let reports = try writeReports(generatedOutputs, to: outputURL)

        printReport(for: generatedOutputs, inputURL: inputURL, outputURL: outputURL, options: options, root: root)
        for report in reports {
            print("Report      : \(report.path)")
        }
    } catch let error as CLIError {
        fputs("\(error.message)\n", stderr)
        fputs("Run with --help to see the available options.\n", stderr)
        exit(1)
    } catch {
        fputs("error: \(error.localizedDescription)\n", stderr)
        exit(1)
    }
}
