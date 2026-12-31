//
//  SVDPatchTests.swift
//  SwiftARMGeneratorTests
//

import Foundation
import XCTest
@testable import SwiftARMGenerator

final class SVDPatchTests: XCTestCase {
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("halgen-patch-tests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    private let svd = """
    <?xml version="1.0" ?>
    <device>
      <name>TESTCHIP</name>
      <peripherals>
        <peripheral>
          <name>PM</name>
          <baseAddress>0x40000400</baseAddress>
          <registers>
            <register>
              <name>RCAUSE</name>
              <addressOffset>0x38</addressOffset>
              <size>8</size>
              <fields>
                <field>
                  <name>POR</name>
                  <bitOffset>0</bitOffset>
                  <bitWidth>1</bitWidth>
                </field>
              </fields>
            </register>
          </registers>
        </peripheral>
        <peripheral>
          <name>SERCOM0</name>
          <baseAddress>0x42000800</baseAddress>
          <registers>
            <cluster>
              <name>SPI</name>
              <addressOffset>0x0</addressOffset>
              <register>
                <name>CTRLB</name>
                <addressOffset>0x04</addressOffset>
                <size>32</size>
              </register>
            </cluster>
          </registers>
        </peripheral>
        <peripheral derivedFrom="SERCOM0">
          <name>SERCOM1</name>
          <baseAddress>0x42000C00</baseAddress>
        </peripheral>
      </peripherals>
    </device>
    """

    private func writePatch(_ body: String) throws {
        try body.write(to: directory.appendingPathComponent("TESTCHIP.json"), atomically: true, encoding: .utf8)
    }

    private func apply() throws -> (data: Data, fileName: String?, applied: [SVDPatchApplication]) {
        try SVDPatcher.apply(svdData: Data(svd.utf8), device: "TESTCHIP", patchDirectory: directory)
    }

    func testNoPatchFileLeavesSVDUnchanged() throws {
        let result = try apply()
        XCTAssertEqual(result.data, Data(svd.utf8))
        XCTAssertNil(result.fileName)
        XCTAssertTrue(result.applied.isEmpty)
    }

    func testSetAddAndDerivedClusterPathApply() throws {
        try writePatch("""
        {
          "format": "halgen-svd-patch",
          "version": 1,
          "device": "TESTCHIP",
          "patches": [
            { "path": "PM.RCAUSE", "set": { "access": "read-only" } },
            { "path": "PM.RCAUSE", "addField": { "name": "WDT", "bitOffset": 3, "bitWidth": 1 } },
            { "path": "SERCOM1.SPI.CTRLB", "set": { "description": "patched" } }
          ]
        }
        """)
        let result = try apply()
        let xml = String(decoding: result.data, as: UTF8.self)
        XCTAssertEqual(result.applied.count, 3)
        XCTAssertTrue(xml.contains("<access>read-only</access>"))
        XCTAssertTrue(xml.contains("<name>WDT</name>"))
        XCTAssertTrue(xml.contains("<description>patched</description>"))
        XCTAssertEqual(result.applied[2].target, "SERCOM1 (via SERCOM0).SPI.CTRLB")
        XCTAssertNoThrow(try SVDDecoder().decode(data: result.data))
    }

    func testMissingTargetFails() throws {
        try writePatch("""
        { "format": "halgen-svd-patch", "version": 1, "device": "TESTCHIP",
          "patches": [ { "path": "PM.NOPE", "set": { "size": "16" } } ] }
        """)
        XCTAssertThrowsError(try apply()) { error in
            XCTAssertTrue(String(describing: error).contains("PM.NOPE"), String(describing: error))
        }
    }

    func testUnknownSetKeyFails() throws {
        try writePatch("""
        { "format": "halgen-svd-patch", "version": 1, "device": "TESTCHIP",
          "patches": [ { "path": "PM.RCAUSE", "set": { "colour": "blue" } } ] }
        """)
        XCTAssertThrowsError(try apply())
    }

    func testDeviceMismatchFails() throws {
        try writePatch("""
        { "format": "halgen-svd-patch", "version": 1, "device": "OTHER", "patches": [] }
        """)
        XCTAssertThrowsError(try apply())
    }

    func testDuplicateAddedFieldFails() throws {
        try writePatch("""
        { "format": "halgen-svd-patch", "version": 1, "device": "TESTCHIP",
          "patches": [ { "path": "PM.RCAUSE", "addField": { "name": "POR", "bitOffset": 0, "bitWidth": 1 } } ] }
        """)
        XCTAssertThrowsError(try apply())
    }
}

final class NameCollisionResolverTests: XCTestCase {
    func testDuplicateMembersGetRegisterPrefix() {
        let source = """
        struct PowerManager {
            // MARK: - INTENCLR - Interrupt Enable Clear (Offset 0x34, 8-bit)
            static var ckrdy: Bool {
                get { true }
            }
            // MARK: - INTFLAG - Interrupt Flag Status and Clear (Offset 0x36, 8-bit)
            static var ckrdy: Bool {
                get { true }
            }
            static var unique: Bool {
                get { true }
            }
        }
        """
        let result = NameCollisionResolver.resolve(content: source, fileName: "PowerManager.swift")
        XCTAssertTrue(result.content.contains("static var intenclrCkrdy: Bool"))
        XCTAssertTrue(result.content.contains("static var intflagCkrdy: Bool"))
        XCTAssertTrue(result.content.contains("static var unique: Bool"))
        XCTAssertFalse(result.content.contains("static var ckrdy: Bool"))
        XCTAssertEqual(result.collisions.count, 2)
    }

    func testUniqueMembersAndSeparateScopesAreUnchanged() {
        let source = """
        struct SERCOM0 {
            struct SPI {
                static var enable: Bool {
                    get { true }
                }
            }
            struct USART {
                static var enable: Bool {
                    get { true }
                }
            }
        }
        """
        let result = NameCollisionResolver.resolve(content: source, fileName: "SERCOM0.swift")
        XCTAssertEqual(result.content, source)
        XCTAssertTrue(result.collisions.isEmpty)
    }
}
