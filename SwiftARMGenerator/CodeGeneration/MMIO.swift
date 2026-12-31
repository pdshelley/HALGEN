//
//  MMIO.swift
//  SwiftARMGenerator
//
//  The single volatile MMIO primitive used by all generated ARM code.
//

import Foundation

/// Emits the MMIO support file that is compiled together with the generated
/// peripheral files. Each access is a call to a C function that performs a
/// volatile load or store of exactly 8, 16 or 32 bits (see MMIO.c).
func generatedMMIOSwiftSource(moduleName: String) -> String {
    generatedFileHeader(
        fileName: "MMIO.swift",
        moduleName: moduleName,
        description: "Volatile MMIO primitive used by all generated ARM code."
    ) + """
    // Implemented in MMIO.c with volatile 8-, 16- and 32-bit accesses.

    @_silgen_name("halgen_mmio_read_u8")
    func halgenMMIOReadUInt8(_ address: UInt) -> UInt8

    @_silgen_name("halgen_mmio_read_u16")
    func halgenMMIOReadUInt16(_ address: UInt) -> UInt16

    @_silgen_name("halgen_mmio_read_u32")
    func halgenMMIOReadUInt32(_ address: UInt) -> UInt32

    @_silgen_name("halgen_mmio_write_u8")
    func halgenMMIOWriteUInt8(_ address: UInt, _ value: UInt8)

    @_silgen_name("halgen_mmio_write_u16")
    func halgenMMIOWriteUInt16(_ address: UInt, _ value: UInt16)

    @_silgen_name("halgen_mmio_write_u32")
    func halgenMMIOWriteUInt32(_ address: UInt, _ value: UInt32)

    """
}

/// C implementations of the MMIO primitive. Written next to the generated Swift
/// files so the generated HAL does not depend on external C helpers.
func generatedMMIOCSource() -> String {
    """
    //
    //  MMIO.c
    //  SAMD21
    //
    //  Volatile MMIO primitive used by all generated ARM code.
    //  ARM generator by Friso De Backer.
    //

    #include <stdint.h>

    uint8_t halgen_mmio_read_u8(uintptr_t address) {
        return *(volatile uint8_t *)address;
    }

    uint16_t halgen_mmio_read_u16(uintptr_t address) {
        return *(volatile uint16_t *)address;
    }

    uint32_t halgen_mmio_read_u32(uintptr_t address) {
        return *(volatile uint32_t *)address;
    }

    void halgen_mmio_write_u8(uintptr_t address, uint8_t value) {
        *(volatile uint8_t *)address = value;
    }

    void halgen_mmio_write_u16(uintptr_t address, uint16_t value) {
        *(volatile uint16_t *)address = value;
    }

    void halgen_mmio_write_u32(uintptr_t address, uint32_t value) {
        *(volatile uint32_t *)address = value;
    }

    """
}

enum MMIOGenerationError: Error, LocalizedError {
    case missingRegisterSize(peripheral: String, register: String)
    case unsupportedRegisterSize(peripheral: String, register: String, size: Int)

    var errorDescription: String? {
        switch self {
        case let .missingRegisterSize(peripheral, register):
            return "register \(peripheral).\(register) has no size; native-width access requires an explicit SVD size"
        case let .unsupportedRegisterSize(peripheral, register, size):
            return "register \(peripheral).\(register) has unsupported size \(size); expected 8, 16 or 32"
        }
    }
}

/// Returns the register's native access width in bits. Fails if the size is
/// missing or is not 8, 16 or 32.
func svdRequiredRegisterSize(_ register: SVDRegister, peripheral: String) throws -> Int {
    guard let size = register.size else {
        throw MMIOGenerationError.missingRegisterSize(peripheral: peripheral, register: register.name)
    }
    guard size == 8 || size == 16 || size == 32 else {
        throw MMIOGenerationError.unsupportedRegisterSize(peripheral: peripheral, register: register.name, size: size)
    }
    return size
}

func mmioReadExpression(addressExpression: String, registerSize: Int) -> String {
    switch registerSize {
    case 8:
        return "UInt32(halgenMMIOReadUInt8(\(addressExpression)))"
    case 16:
        return "UInt32(halgenMMIOReadUInt16(\(addressExpression)))"
    default:
        return "halgenMMIOReadUInt32(\(addressExpression))"
    }
}

func mmioWriteStatement(addressExpression: String, registerSize: Int, valueExpression: String) -> String {
    switch registerSize {
    case 8:
        return "halgenMMIOWriteUInt8(\(addressExpression), UInt8(truncatingIfNeeded: \(valueExpression)))"
    case 16:
        return "halgenMMIOWriteUInt16(\(addressExpression), UInt16(truncatingIfNeeded: \(valueExpression)))"
    default:
        return "halgenMMIOWriteUInt32(\(addressExpression), \(valueExpression))"
    }
}

/// Write semantics of a register or field.
enum SVDWriteSemantics {
    case normal
    /// Writing a 1 changes the bit (clears a flag, clears or sets an enable);
    /// writing a 0 has no effect. Read-modify-write would rewrite the 1s it read.
    case writeOne
}

func svdWriteSemantics(modifiedWriteValues: String?) -> SVDWriteSemantics? {
    guard let raw = modifiedWriteValues?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() else {
        return nil
    }
    switch raw {
    case "onetoclear", "onetoset", "onetotoggle":
        return .writeOne
    default:
        return .normal
    }
}

/// Register-level semantics: the register's own modifiedWriteValues, otherwise
/// normal. A register with only some write-one fields (SERCOM STATUS) is mixed,
/// so its fields are decided individually by svdFieldWriteSemantics.
func svdRegisterWriteSemantics(_ register: SVDRegister) -> SVDWriteSemantics {
    svdWriteSemantics(modifiedWriteValues: register.modifiedWriteValues) ?? .normal
}

/// Field-level semantics: the field's own modifiedWriteValues, otherwise the
/// register's own value, otherwise normal.
func svdFieldWriteSemantics(_ field: SVDField, register: SVDRegister) -> SVDWriteSemantics {
    if let semantics = svdWriteSemantics(modifiedWriteValues: field.modifiedWriteValues) {
        return semantics
    }
    if let semantics = svdWriteSemantics(modifiedWriteValues: register.modifiedWriteValues) {
        return semantics
    }
    return .normal
}

func svdAccessIsWriteOnly(_ access: String?) -> Bool {
    switch access?.lowercased() {
    case "write-only", "w":
        return true
    default:
        return false
    }
}

/// Mask of the bits in a register that are write-one fields, used so that a
/// read-modify-write of a normal field never writes 1s back to write-one bits.
func svdWriteOneFieldMask(_ register: SVDRegister) -> UInt32 {
    guard svdWriteSemantics(modifiedWriteValues: register.modifiedWriteValues) == nil else {
        return 0
    }
    var mask: UInt32 = 0
    for field in register.fields where svdWriteSemantics(modifiedWriteValues: field.modifiedWriteValues) == .writeOne {
        guard let offset = field.bitOffset, let width = field.bitWidth, width > 0 else { continue }
        let fieldMask = width >= 32 ? UInt32.max : ((UInt32(1) << UInt32(width)) - 1) << UInt32(offset)
        mask |= fieldMask
    }
    return mask
}

/// Fails generation if any register in the device has no size, or a size other
/// than 8, 16 or 32 bits. Native-width access depends on the SVD size.
func svdValidateRegisterSizes(_ device: SVDDevice) throws {
    func check(_ registers: [SVDRegister], clusters: [SVDCluster], peripheral: String) throws {
        for register in registers {
            _ = try svdRequiredRegisterSize(register, peripheral: peripheral)
        }
        for cluster in clusters {
            try check(cluster.registers, clusters: cluster.clusters, peripheral: peripheral + "." + cluster.name)
        }
    }
    for peripheral in device.peripherals {
        try check(peripheral.registers, clusters: peripheral.clusters, peripheral: peripheral.name)
    }
}
