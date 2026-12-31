//
//  MMIOTests.swift
//  SwiftARMGeneratorTests
//

import Foundation
import XCTest
@testable import SwiftARMGenerator

final class MMIOTests: XCTestCase {
    private func decode(_ xml: String) throws -> SVDDevice {
        try SVDDecoder().decode(data: Data(xml.utf8))
    }

    private func device(registers: String, peripheralSize: String = "") -> String {
        """
        <?xml version="1.0" ?>
        <device>
          <name>TESTCHIP</name>
          <size>32</size>
          <peripherals>
            <peripheral>
              <name>PM</name>
              <baseAddress>0x40000400</baseAddress>
              \(peripheralSize)
              <registers>
                \(registers)
              </registers>
            </peripheral>
          </peripherals>
        </device>
        """
    }

    private func register(_ name: String, size: String?, access: String? = nil, modifiedWriteValues: String? = nil, fields: String = "") -> String {
        """
        <register>
          <name>\(name)</name>
          <addressOffset>0x00</addressOffset>
          \(size.map { "<size>\($0)</size>" } ?? "")
          \(access.map { "<access>\($0)</access>" } ?? "")
          \(modifiedWriteValues.map { "<modifiedWriteValues>\($0)</modifiedWriteValues>" } ?? "")
          <fields>
            \(fields)
          </fields>
        </register>
        """
    }

    private func field(_ name: String, offset: Int, width: Int = 1, access: String? = nil, modifiedWriteValues: String? = nil) -> String {
        """
        <field>
          <name>\(name)</name>
          <bitOffset>\(offset)</bitOffset>
          <bitWidth>\(width)</bitWidth>
          \(access.map { "<access>\($0)</access>" } ?? "")
          \(modifiedWriteValues.map { "<modifiedWriteValues>\($0)</modifiedWriteValues>" } ?? "")
        </field>
        """
    }

    private func generate(_ register: SVDRegister, writeBehavior: SVDRegisterWriteBehavior = .normal) -> String {
        generateSVDRegister(
            register: register,
            baseName: "PM_BASE",
            indentation: 4,
            writeBehavior: writeBehavior,
            registerData: { _ in SupplementalRegisterData(variableName: "", valueType: "", defaultValue: "", documentation: "", access: "") },
            bitfieldData: { _ in SupplementalBitfieldData(variableName: "", valueType: "", defaultValue: "", documentation: "", access: .readWrite) }
        )
    }

    // MARK: - Width selection

    func testRequiredSizeAcceptsNativeWidths() throws {
        for size in [8, 16, 32] {
            let d = try decode(device(registers: register("R", size: String(size))))
            XCTAssertEqual(try svdRequiredRegisterSize(d.peripherals[0].registers[0], peripheral: "PM"), size)
        }
    }

    func testMissingRegisterSizeFailsGeneration() throws {
        let d = try decode(device(registers: register("NOSIZE", size: nil)))
        XCTAssertThrowsError(try svdValidateRegisterSizes(d)) { error in
            guard case MMIOGenerationError.missingRegisterSize(let peripheral, let register) = error else {
                return XCTFail("unexpected error \(error)")
            }
            XCTAssertEqual(peripheral, "PM")
            XCTAssertEqual(register, "NOSIZE")
        }
    }

    func testUnsupportedRegisterSizeFailsGeneration() throws {
        let d = try decode(device(registers: register("ODD", size: "64")))
        XCTAssertThrowsError(try svdValidateRegisterSizes(d)) { error in
            guard case MMIOGenerationError.unsupportedRegisterSize(_, let register, let size) = error else {
                return XCTFail("unexpected error \(error)")
            }
            XCTAssertEqual(register, "ODD")
            XCTAssertEqual(size, 64)
        }
    }

    func testAccessorsUseNativeWidthPrimitive() throws {
        let expectations: [(String, String, String)] = [
            ("8", "UInt32(halgenMMIOReadUInt8(PM_BASE))", "halgenMMIOWriteUInt8(PM_BASE, UInt8(truncatingIfNeeded: newValue))"),
            ("16", "UInt32(halgenMMIOReadUInt16(PM_BASE))", "halgenMMIOWriteUInt16(PM_BASE, UInt16(truncatingIfNeeded: newValue))"),
            ("32", "halgenMMIOReadUInt32(PM_BASE)", "halgenMMIOWriteUInt32(PM_BASE, newValue)"),
        ]
        for (size, read, write) in expectations {
            let d = try decode(device(registers: register("R", size: size)))
            let code = generate(d.peripherals[0].registers[0])
            XCTAssertTrue(code.contains(read), "size \(size): \(code)")
            XCTAssertTrue(code.contains(write), "size \(size): \(code)")
            XCTAssertFalse(code.contains("UnsafeMutablePointer"))
            XCTAssertFalse(code.contains("_volatileRegister"))
        }
    }

    // MARK: - Access rules

    func testWriteOnlyRegisterHasNoGetter() throws {
        let d = try decode(device(registers: register("WRCONFIG", size: "32", access: "write-only")))
        let code = generate(d.peripherals[0].registers[0])
        XCTAssertTrue(code.contains("static func write"), code)
        XCTAssertFalse(code.contains("get {"), code)
        XCTAssertFalse(code.contains("halgenMMIORead"), code)
        XCTAssertTrue(code.contains("halgenMMIOWriteUInt32"), code)
    }

    func testReadOnlyRegisterHasNoSetter() throws {
        let d = try decode(device(registers: register("RCAUSE", size: "8", access: "read-only", fields: field("POR", offset: 0))))
        let code = generate(d.peripherals[0].registers[0])
        XCTAssertTrue(code.contains("halgenMMIOReadUInt8"), code)
        XCTAssertFalse(code.contains("set {"), code)
        XCTAssertFalse(code.contains("halgenMMIOWrite"), code)
    }

    // MARK: - Write-one semantics

    func testRegisterModifiedWriteValuesDecode() throws {
        let d = try decode(device(registers: register("INTFLAG", size: "8", modifiedWriteValues: "oneToClear")))
        XCTAssertEqual(d.peripherals[0].registers[0].modifiedWriteValues, "oneToClear")
        XCTAssertEqual(svdWriteBehavior(for: d.peripherals[0].registers[0]), .writeOneToClear)
    }

    func testWriteOneBitSetterWritesOnlyItsBitWithoutReading() throws {
        let fields = field("A", offset: 0) + field("B", offset: 1)
        let d = try decode(device(registers: register("INTFLAG", size: "8", modifiedWriteValues: "oneToClear", fields: fields)))
        let reg = d.peripherals[0].registers[0]
        let code = generate(reg, writeBehavior: svdWriteBehavior(for: reg))
        // Bit setters write only their own bit through the register setter,
        // which is a plain native-width write for write-one registers.
        XCTAssertTrue(code.contains("set {\n            if newValue { intflag = UInt32(1) << 0 }\n        }"), code)
        XCTAssertTrue(code.contains("halgenMMIOWriteUInt8(PM_BASE, UInt8(truncatingIfNeeded: newValue))"), code)
        // No read-modify-write anywhere in the register or its bitfields.
        XCTAssertFalse(code.contains("| (UInt32(1)"), code)
        XCTAssertFalse(code.contains("& ~(UInt32(1)"), code)
        let bitSetterLines = code.split(separator: "\n").filter { $0.contains("if newValue {") }
        XCTAssertEqual(bitSetterLines.count, 2, code)
    }

    func testMixedRegisterMasksWriteOneBitsOnReadModifyWrite() throws {
        let fields = field("FLAG", offset: 0, modifiedWriteValues: "oneToClear")
            + field("STATE", offset: 4, width: 2)
            + field("RO", offset: 2, access: "read-only")
        let d = try decode(device(registers: register("STATUS", size: "16", fields: fields)))
        let reg = d.peripherals[0].registers[0]
        XCTAssertEqual(svdRegisterWriteSemantics(reg), .normal)
        XCTAssertEqual(svdWriteOneFieldMask(reg), 0x1)
        let code = generate(reg, writeBehavior: svdWriteBehavior(for: reg))
        // Write-one field: direct write of only that bit.
        XCTAssertTrue(code.contains("if newValue { status = UInt32(1) << 0 }"), code)
        // Normal field: read-modify-write that clears the write-one bit in the written value.
        XCTAssertTrue(code.contains("& ~0x01"), code)
        // Read-only field has no setter.
        if let ro = code.range(of: "static var ro: Bool {") {
            let body = code[ro.lowerBound...].prefix(200)
            XCTAssertFalse(body.contains("set {"), String(body))
        } else {
            XCTFail("read-only field accessor missing: \(code)")
        }
    }

    func testPinnedSAMD21PatchesMarkInterruptRegisters() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let svdURL = root.appendingPathComponent("svds/ATSAMD21E18A.svd")
        let data = try Data(contentsOf: svdURL)
        let patched = try SVDPatcher.apply(
            svdData: data,
            device: "ATSAMD21E18A",
            patchDirectory: root.appendingPathComponent("patches", isDirectory: true)
        )
        let d = try SVDDecoder().decode(data: patched.data)
        let sercom = try XCTUnwrap(d.peripherals.first { $0.name == "SERCOM0" })
        let spi = try XCTUnwrap(sercom.clusters.first { $0.name == "SPI" })
        for name in ["INTFLAG", "INTENCLR", "INTENSET"] {
            let reg = try XCTUnwrap(spi.registers.first { $0.name == name })
            XCTAssertEqual(svdRegisterWriteSemantics(reg), .writeOne, name)
        }
        let status = try XCTUnwrap(spi.registers.first { $0.name == "STATUS" })
        let bufovf = try XCTUnwrap(status.fields.first { $0.name == "BUFOVF" })
        XCTAssertEqual(svdFieldWriteSemantics(bufovf, register: status), .writeOne)
    }
}
