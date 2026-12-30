//===----------------------------------------------------------------------===//
//
// SPI0.swift
// CoreAVR
//
// Created by Swift AVR Generator on <DATE>.
// Copyright © <YEAR> Paul Shelley. All rights reserved.
//
//===----------------------------------------------------------------------===//


public typealias spi0 = SPI0

public struct SPI0: SPIPort {
    /// SPCR – SPI Control Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x4C)       | SPIE  |  SPE  | DORD  | MSTR  | CPOL  | CPHA  | SPR1  | SPR0  |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var controlRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x4C)
        }
        set {
            _volatileRegisterWriteUInt8(0x4C, newValue)
        }
    }

    /// SPIE - SPI Interrupt Enable
    @inlinable
    @inline(__always)
    public static var interruptEnable: Bool {
        get {
            let flag = (controlRegister & 0b10000000) >> UInt8(7)
            return flag == 1
        }
        set {
            controlRegister = (controlRegister & ~0b10000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(7))
        }
    }

    /// SPE - SPI Enable
    @inlinable
    @inline(__always)
    public static var enable: Bool {
        get {
            let flag = (controlRegister & 0b01000000) >> UInt8(6)
            return flag == 1
        }
        set {
            controlRegister = (controlRegister & ~0b01000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(6))
        }
    }

    /// DORD - Data Order
    @inlinable
    @inline(__always)
    public static var dataOrder: SPI.DataOrder {
        get {
            let mode = (controlRegister & 0b00100000) >> UInt8(5)
            return SPI.DataOrder.init(rawValue: mode) ?? .mostSignificantBitFirst
        }
        set {
            controlRegister = (controlRegister & ~0b00100000) | ((newValue.rawValue & 0b00000001) << UInt8(5))
        }
    }

    /// MSTR - Master/Slave Select
    @inlinable
    @inline(__always)
    public static var masterSlaveSelect: Bool {
        get {
            let flag = (controlRegister & 0b00010000) >> UInt8(4)
            return flag == 1
        }
        set {
            controlRegister = (controlRegister & ~0b00010000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(4))
        }
    }

    /// CPOL - Clock polarity
    @inlinable
    @inline(__always)
    public static var clockPolarity: SPI.ClockPolarity {
        get {
            let mode = (controlRegister & 0b00001000) >> UInt8(3)
            return SPI.ClockPolarity.init(rawValue: mode) ?? .rising
        }
        set {
            controlRegister = (controlRegister & ~0b00001000) | ((newValue.rawValue & 0b00000001) << UInt8(3))
        }
    }

    /// CPHA - Clock Phase
    @inlinable
    @inline(__always)
    public static var clockPhase: SPI.ClockPhase {
        get {
            let mode = (controlRegister & 0b00000100) >> UInt8(2)
            return SPI.ClockPhase.init(rawValue: mode) ?? .sample
        }
        set {
            controlRegister = (controlRegister & ~0b00000100) | ((newValue.rawValue & 0b00000001) << UInt8(2))
        }
    }

    /// SPR - SPI Clock Rate Selects
    @inlinable
    @inline(__always)
    public static var clockRateSelectBits:  {
        get {
            let mode = (controlRegister & 0b00000011) >> UInt8(0)
            return .init(rawValue: mode) ??
        }
        set {
            controlRegister = (controlRegister & ~0b00000011) | (newValue.rawValue & 0b00000011)
        }
    }

    /// SPSR – SPI Status Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x4D)       | SPIF  | WCOL  |   -   |   -   |   -   |   -   |   -   | SPI2X |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |   R   |   R   |   R   |   R   |   R   |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var statusRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x4D)
        }
        set {
            _volatileRegisterWriteUInt8(0x4D, newValue)
        }
    }

    /// SPIF - SPI Interrupt Flag
    @inlinable
    @inline(__always)
    public static var interruptFlag: Bool {
        get {
            let flag = (statusRegister & 0b10000000) >> UInt8(7)
            return flag == 1
        }
        set {
            statusRegister = (statusRegister & ~0b10000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(7))
        }
    }

    /// WCOL - Write Collision Flag
    @inlinable
    @inline(__always)
    public static var writeCollisionFlag: Bool {
        get {
            let flag = (statusRegister & 0b01000000) >> UInt8(6)
            return flag == 1
        }
        set {
            statusRegister = (statusRegister & ~0b01000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(6))
        }
    }

    /// SPI2X - Double SPI Speed Bit
    @inlinable
    @inline(__always)
    public static var doubleSPISpeedBit: Bool {
        get {
            let flag = (statusRegister & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            statusRegister = (statusRegister & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }

    /// SPDR – SPI Data Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x4E)       |                             SPDR                              |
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
            _volatileRegisterReadUInt8(0x4E)
        }
        set {
            _volatileRegisterWriteUInt8(0x4E, newValue)
        }
    }

    @inlinable
    @inline(__always)
    public static func setup() {
        let savedStatus = cpuCore.statusRegister
        cpuCore.globalInterruptEnable = false

        GPIO.pb2.setDataDirection(.output) // SS
        GPIO.pb5.setDataDirection(.output) // SCK
        GPIO.pb3.setDataDirection(.output) // MOSI
        GPIO.pb4.setDataDirection(.input) // MISO

        masterSlaveSelect = true
        enable = true

        cpuCore.statusRegister = savedStatus
    }
}