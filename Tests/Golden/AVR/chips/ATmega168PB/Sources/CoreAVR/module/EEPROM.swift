//===----------------------------------------------------------------------===//
//
// EEPROM.swift
// CoreAVR
//
// Created by Swift AVR Generator on <DATE>.
// Copyright © <YEAR> Paul Shelley. All rights reserved.
//
//===----------------------------------------------------------------------===//


public typealias eeprom = EEPROM

public struct EEPROM {
    /// EEAR – EEPROM Address Register  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x41)       |                             EEAR                              |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var addressRegisterL: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x41)
        }
        set {
            _volatileRegisterWriteUInt8(0x41, newValue)
        }
    }

    /// EEAR – EEPROM Address Register  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x42)       |                             EEAR                              |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var addressRegisterH: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x42)
        }
        set {
            _volatileRegisterWriteUInt8(0x42, newValue)
        }
    }

    /// EEAR – EEPROM Address Register  Bytes
    @inlinable
    @inline(__always)
    public static var addressRegister: UInt16 {
        get {
            atomic {
                _volatileRegisterReadUInt16(0x41)
            }
        }
        set {
            atomic {
                _volatileRegisterWriteUInt16(0x41, newValue)
            }
        }
    }

    /// EEDR – EEPROM Data Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x40)       |                             EEDR                              |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var dataRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x40)
        }
        set {
            _volatileRegisterWriteUInt8(0x40, newValue)
        }
    }

    /// EECR – EEPROM Control Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x3F)       |   -   |   -   | EEPM1 | EEPM0 | EERIE | EEMPE | EEPE  | EERE  |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |   R   |   R   |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var controlRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x3F)
        }
        set {
            _volatileRegisterWriteUInt8(0x3F, newValue)
        }
    }

    /// EEPM - EEPROM Programming Mode Bits
    @inlinable
    @inline(__always)
    public static var mode: EEPROM.Mode {
        get {
            let mode = (controlRegister & 0b00110000) >> UInt8(4)
            return EEPROM.Mode.init(rawValue: mode) ?? .eraseAndWrite
        }
        set {
            controlRegister = (controlRegister & ~0b00110000) | ((newValue.rawValue & 0b00000011) << UInt8(4))
        }
    }

    /// EERIE - EEPROM Ready Interrupt Enable
    @inlinable
    @inline(__always)
    public static var readyInterruptEnable: Bool {
        get {
            let flag = (controlRegister & 0b00001000) >> UInt8(3)
            return flag == 1
        }
        set {
            controlRegister = (controlRegister & ~0b00001000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(3))
        }
    }

    /// EEMPE - EEPROM Master Write Enable
    @inlinable
    @inline(__always)
    public static var masterWriteEnable: Bool {
        get {
            let flag = (controlRegister & 0b00000100) >> UInt8(2)
            return flag == 1
        }
        set {
            controlRegister = (controlRegister & ~0b00000100) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(2))
        }
    }

    /// EEPE - EEPROM Write Enable
    @inlinable
    @inline(__always)
    public static var writeEnable: Bool {
        get {
            let flag = (controlRegister & 0b00000010) >> UInt8(1)
            return flag == 1
        }
        set {
            controlRegister = (controlRegister & ~0b00000010) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(1))
        }
    }

    /// EERE - EEPROM Read Enable
    @inlinable
    @inline(__always)
    public static var readEnable: Bool {
        get {
            let flag = (controlRegister & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            controlRegister = (controlRegister & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }
    /// EEPROM Programming Mode
    ///
    /// The EEPROM Programming mode bit setting defines which programming action will be triggered when
    /// writing EEPE. It is possible to program data in one atomic operation (erase the old value and program the
    /// new value) or to split the erase and write operations into two different operations.
    ///
    /// Table 10-1. EEPROM Mode Bits
    /// ```
    /// -------------------------------------------------------------------------------------
    /// | EEPM [1:0]   | Typical Programming Time | Operation                               |
    /// -------------------------------------------------------------------------------------
    /// |      00      |          3.4 ms          | Erase and Write in one Atomic operation |
    /// -------------------------------------------------------------------------------------
    /// |      01      |          1.8 ms          | Erase Only                              |
    /// -------------------------------------------------------------------------------------
    /// |      10      |          1.8 ms          | Write Only                              |
    /// -------------------------------------------------------------------------------------
    /// |      11      |                          | Reserved for future use                 |
    /// -------------------------------------------------------------------------------------
    /// ```
    public enum Mode: UInt8 {
        case eraseAndWrite = 0
        case eraseOnly = 1
        case writeOnly = 2
    }

    /// An internal read function that does not turn off interrupts. This can be used to loop through multiple memory locations to read larger chunks of data.
    /// - Parameter address: EEPROM Memory Address to be read.
    /// - Returns: UInt8 representation of data.
    private static func rawRead(address: UInt16) -> UInt8 {
        while writeEnable {
        }                    // Wait for completion of previous write
        addressRegister = address                // Set up address register
        readEnable = true                        // Start eeprom read by writing EERE
        let data = dataRegister                  // Get Data
        return data
    }

    /// EEPROM read function that reads a single byte of data. This temporarily turns off interrupts so the read is not interrupted.
    /// - Parameter address: EEPROM Memory Address to be read.
    /// - Returns: UInt8 representation of data.
    public static func read(address: UInt16) -> UInt8 {
        let savedStatus = cpuCore.statusRegister // Save AVR Status Register (SREG) state so it can be restored later.
        cpuCore.globalInterruptEnable = false    // Turn off interrupts.
        let data = rawRead(address: address)     // Get Data
        cpuCore.statusRegister = savedStatus     // Restore Interrupts
        return data
    }

    /// EEPROM read function that reads two bytes of data and returns them as a single UInt16. This temporarily turns off interrupts so the read is not interrupted.
    /// - Parameter address: The start EEPROM Memory Address to be read, then incremented to read a second address.
    /// - Returns: UInt16 representation of data from two 8 bit memory addresses.
    public static func read16(address: UInt16) -> UInt16 {
        let savedStatus = cpuCore.statusRegister // Save AVR Status Register (SREG) state so it can be restored later.
        cpuCore.globalInterruptEnable = false    // Turn off interrupts.
        let byte0 = rawRead(address: address)
        let byte1 = rawRead(address: address + 1)
        cpuCore.statusRegister = savedStatus     // Restore Interrupts
        return (UInt16(byte1) << 8) | UInt16(byte0)
    }

    /// EEPROM read function that reads four bytes of data and returns them as a single UInt32. This temporarily turns off interrupts so the read is not interrupted.
    /// - Parameter address: The start EEPROM Memory Address to be read, then incremented to read a second, third, and fourth addresses.
    /// - Returns: UInt32 representation of data from four 8 bit memory addresses.
    public static func read32(address: UInt16) -> UInt32 {
        let savedStatus = cpuCore.statusRegister // Save AVR Status Register (SREG) state so it can be restored later.
        cpuCore.globalInterruptEnable = false    // Turn off interrupts.
        let byte0 = rawRead(address: address)
        let byte1 = rawRead(address: address + 1)
        let byte2 = rawRead(address: address + 2)
        let byte3 = rawRead(address: address + 3)
        cpuCore.statusRegister = savedStatus     // Restore Interrupts
        return (UInt32(byte3) << 24) | (UInt32(byte2) << 16) | (UInt32(byte1) << 8) | UInt32(byte0)
    }

    /// An internal write function that does not turn off interrupts. This can be used to loop through multiple memory locations to write larger chunks of data.
    /// - Parameters:
    ///   - address: EEPROM Memory Address to be written.
    ///   - data: Byte of data to be written.
    private static func rawWrite(address: UInt16, data: UInt8) {
        while writeEnable {
        }                    // Wait for completion of previous write
        addressRegister = address                // Set up address and Data Registers
        dataRegister = data                      // Write Data
        masterWriteEnable = true                 // Write logical one to EEMPE
        writeEnable = true                       // Start eeprom write by setting EEPE
    }

    /// EEPROM write function that writes a single byte of data. This temporarily turns off interrupts so the write is not interrupted.
    /// - Parameters:
    ///   - address: EEPROM Memory Address to be written.
    ///   - data: Byte of data to be written.
    public static func write(address: UInt16, data: UInt8) {
        let savedStatus = cpuCore.statusRegister // Save AVR Status Register (SREG) state so it can be restored later.
        cpuCore.globalInterruptEnable = false    // Turn off interrupts.
        rawWrite(address: address, data: data)   // Write Data
        cpuCore.statusRegister = savedStatus     // Restore Interrupts
    }

    /// EEPROM write function that writes two bytes of data. This temporarily turns off interrupts so the write is not interrupted.
    /// - Parameters:
    ///   - address: The start EEPROM Memory Address to be written, then incremented to write a second address.
    ///   - data: Two bytes of data written over two memory addresses.
    public static func write(address: UInt16, data: UInt16) {
        let savedStatus = cpuCore.statusRegister                  // Save AVR Status Register (SREG) state so it can be restored later.
        cpuCore.globalInterruptEnable = false                     // Turn off interrupts.
        rawWrite(address: address, data: UInt8(data))
        rawWrite(address: (address + 1), data: UInt8(data >> 8))
        cpuCore.statusRegister = savedStatus                      // Restore Interrupts
    }

    /// EEPROM write function that writes four bytes of data. This temporarily turns off interrupts so the write is not interrupted.
    /// - Parameters:
    ///   - address: The start EEPROM Memory Address to be written, then incremented to write a second, third, and fourth addresses.
    ///   - data: Four bytes of data written over four memory addresses.
    public static func write(address: UInt16, data: UInt32) {
        let savedStatus = cpuCore.statusRegister                  // Save AVR Status Register (SREG) state so it can be restored later.
        cpuCore.globalInterruptEnable = false                     // Turn off interrupts.
        rawWrite(address: address, data: UInt8(data))
        rawWrite(address: (address + 1), data: UInt8(data >> 8))
        rawWrite(address: (address + 2), data: UInt8(data >> 16))
        rawWrite(address: (address + 3), data: UInt8(data >> 24))
        cpuCore.statusRegister = savedStatus                      // Restore Interrupts
    }
}