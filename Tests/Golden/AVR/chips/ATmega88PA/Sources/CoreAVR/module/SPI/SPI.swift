//===----------------------------------------------------------------------===//
//
// SPI.swift
// CoreAVR
//
// Created by Swift AVR Generator on <DATE>.
// Copyright © <YEAR> Paul Shelley. All rights reserved.
//
//===----------------------------------------------------------------------===//




public enum SPI {
    /// SPI Clock Polarity.
    public enum ClockPolarity: UInt8 {
        case rising = 0
        case falling = 1
    }

    /// SPI Clock Phase.
    public enum ClockPhase: UInt8 {
        case sample = 0
        case setup = 1
    }

    /// SPI Data Order.
    public enum DataOrder: UInt8 {
        case mostSignificantBitFirst = 0
        case leastSignificantBitFirst = 1
    }

    /// SPI Clock Rate Select.
    ///
    /// Combines `SPR1:SPR0` from `SPCR` with `SPI2X` from `SPSR`.
    public enum ClockRateSelect: UInt8 {
        case f4 = 0
        case f16 = 1
        case f64 = 2
        case f128 = 3
        case f2 = 4
        case f8 = 5
        case f32 = 6
        case f64_2 = 7
    }

    /// SPI Mode.
    ///
    /// Mode 0 = CPOL 0, CPHA 0
    /// Mode 1 = CPOL 0, CPHA 1
    /// Mode 2 = CPOL 1, CPHA 0
    /// Mode 3 = CPOL 1, CPHA 1
    public enum Mode: UInt8 {
        case zero = 0
        case one = 1
        case two = 2
        case three = 3
    }
}

public protocol SPIPort {
    associatedtype PortDataType: BinaryInteger

    static var controlRegister: UInt8 { get set }
    static var statusRegister: UInt8 { get set }
    static var dataRegister: PortDataType { get set }

    static var interruptFlag: Bool { get }
    static var dataOrder: SPI.DataOrder { get set }
}

public extension SPIPort {
    /// SPI mode convenience wrapper for `CPOL` and `CPHA`.
    @inlinable
    @inline(__always)
    static var mode: SPI.Mode {
        get {
            let rawMode = (controlRegister & 0b00001100) >> UInt8(2)
            return SPI.Mode(rawValue: rawMode) ?? .zero
        }
        set {
            controlRegister = (controlRegister & ~0b00001100) | ((newValue.rawValue << UInt8(2)) & 0b00001100)
        }
    }

    /// SPI clock rate convenience wrapper for `SPR1:SPR0` and `SPI2X`.
    @inlinable
    @inline(__always)
    static var clockRateSelect: SPI.ClockRateSelect {
        get {
            let rawMode = (controlRegister & 0b00000011) | ((statusRegister & 0b00000001) << UInt8(2))
            return SPI.ClockRateSelect(rawValue: rawMode) ?? .f4
        }
        set {
            controlRegister = (controlRegister & ~0b00000011) | (newValue.rawValue & 0b00000011)
            statusRegister = (statusRegister & ~0b00000001) | ((newValue.rawValue & 0b00000100) >> UInt8(2))
        }
    }
}

public extension SPIPort where PortDataType == UInt8 {
    /// Transfers a single byte and returns the byte received at the same time.
    @inlinable
    @inline(__always)
    @discardableResult
    static func transfer(_ byte: UInt8) -> UInt8 {
        dataRegister = byte
        noOpperation()
        while !interruptFlag {
        }
        return dataRegister
    }

    /// Convenience alias for `transfer(_:)`.
    @inlinable
    @inline(__always)
    @discardableResult
    static func write(_ byte: UInt8) -> UInt8 {
        transfer(byte)
    }

    /// Transfers each byte in-place and replaces the buffer with the received bytes.
    @inlinable
    @inline(__always)
    @discardableResult
    static func transmit(_ buffer: UnsafeMutableBufferPointer<UInt8>) -> UnsafeMutableBufferPointer<UInt8> {
        let receivedBuffer = UnsafeMutableBufferPointer<UInt8>.allocate(capacity: buffer.count)

        for index in 0 ..< buffer.count {
            dataRegister = buffer[index]
            noOpperation()
            while !interruptFlag {
            }
            noOpperation()
            receivedBuffer[index] = dataRegister
        }

        return receivedBuffer
    }

    @inlinable
    @inline(__always)
    static func write16(_ value: UInt16) -> UInt16 {
        let highByte = transfer(UInt8((value & 0xFF00) >> 8))
        let lowByte = transfer(UInt8(value & 0x00FF))
        return (UInt16(highByte) << 8) | UInt16(lowByte)
    }

    @inlinable
    @inline(__always)
    static func write32(_ value: UInt32) -> UInt32 {
        let byte1 = transfer(UInt8((value & 0xFF000000) >> 24))
        let byte2 = transfer(UInt8((value & 0x00FF0000) >> 16))
        let byte3 = transfer(UInt8((value & 0x0000FF00) >> 8))
        let byte4 = transfer(UInt8(value & 0x000000FF))
        return (UInt32(byte1) << 24) | (UInt32(byte2) << 16) | (UInt32(byte3) << 8) | UInt32(byte4)
    }
}
