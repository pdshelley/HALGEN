//===----------------------------------------------------------------------===//
//
// AnalogToDigitalConverter.swift
// CoreAVR
//
// Created by Swift AVR Generator on <DATE>.
// Copyright © <YEAR> Paul Shelley. All rights reserved.
//
//===----------------------------------------------------------------------===//




public enum VoltageReference: UInt8 {
    /// AREF, Internal Vref turned off
    case internalTurnedOff = 0
    /// AVcc with external capacitor at AREF pin
    case externalCapacitor = 1
    // 2 is reserved
    /// Internal 1.1V Voltage Reference with external capacitor at AREF pin
    case interval1v1WithExternalReference = 3
}

public enum AnalogChannel: UInt8 {
    case adc0 = 0
    case adc1 = 1
    case adc2 = 2
    case adc3 = 3
    case adc4 = 4
    case adc5 = 5
    case adc6 = 6
    case adc7 = 7
    case adc8 = 8
    // 9 through 13 are reserved
    case vbg = 14
    case gnd = 15
}

public enum AnalogPrescaler: UInt8 {
    case divide2 = 0
    case divide2x = 1
    case divide4 = 2
    case divide8 = 3
    case divide16 = 4
    case divide32 = 5
    case divide64 = 6
    case divide128 = 7
}

public enum AutoTriggerSource: UInt8 {
    /// Free Running mode
    case freeRunning = 0
    /// Analog Comparator
    case analogComparator = 1
    /// External Interrupt Request 0
    case externalInterrupt0 = 2
    /// Timer/Counter0 Compare Match A
    case timer0CompareMatchA = 3
    /// Timer/Counter0 Overflow
    case timer0Overflow = 4
    /// Timer/Counter1 Compare Match B
    case timer1CompareMatchB = 5
    /// Timer/Counter1 Overflow
    case timer1Overflow = 6
    /// Timer/Counter1 Capture
    case timer1Capture = 7
}

public typealias adc = AnalogToDigitalConverter

public struct AnalogToDigitalConverter {
    public typealias VoltageReferenceSelection = VoltageReference
    public typealias AnalogChannelSelection = AnalogChannel
    public typealias AnalogPrescalerSelection = AnalogPrescaler
    /// ADMUX – The ADC multiplexer Selection Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x7C)       | REFS1 | REFS0 | ADLAR |   -   | MUX3  | MUX2  | MUX1  | MUX0  |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |  R/W  |   R   |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var multiplexerSelectionRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x7C)
        }
        set {
            _volatileRegisterWriteUInt8(0x7C, newValue)
        }
    }

    /// REFS - Reference Selection Bits
    @inlinable
    @inline(__always)
    public static var reference: VoltageReferenceSelection {
        get {
            let mode = (multiplexerSelectionRegister & 0b11000000) >> UInt8(6)
            return VoltageReferenceSelection.init(rawValue: mode) ?? .internalTurnedOff
        }
        set {
            multiplexerSelectionRegister = (multiplexerSelectionRegister & ~0b11000000) | ((newValue.rawValue & 0b00000011) << UInt8(6))
        }
    }

    /// ADLAR - Left Adjust Result
    @inlinable
    @inline(__always)
    public static var leftAdjust: Bool {
        get {
            let flag = (multiplexerSelectionRegister & 0b00100000) >> UInt8(5)
            return flag == 1
        }
        set {
            multiplexerSelectionRegister = (multiplexerSelectionRegister & ~0b00100000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(5))
        }
    }

    /// MUX - Analog Channel Selection Bits
    @inlinable
    @inline(__always)
    public static var channel: AnalogChannelSelection {
        get {
            let mode = (multiplexerSelectionRegister & 0b00001111) >> UInt8(0)
            return AnalogChannelSelection.init(rawValue: mode) ?? .adc0
        }
        set {
            multiplexerSelectionRegister = (multiplexerSelectionRegister & ~0b00001111) | (newValue.rawValue & 0b00001111)
        }
    }

    /// ADC – ADC Data Register  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x78)       |                              ADC                              |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                               R                               |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var dataRegisterL: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x78)
        }
    }

    /// ADC – ADC Data Register  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x79)       |                              ADC                              |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                               R                               |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var dataRegisterH: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x79)
        }
    }

    /// ADC – ADC Data Register  Bytes
    @inlinable
    @inline(__always)
    public static var dataRegister: UInt16 {
        get {
            atomic {
                _volatileRegisterReadUInt16(0x78)
            }
        }
    }

    /// ADCSRA – The ADC Control and Status register A
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x7A)       | ADEN  | ADSC  | ADATE | ADIF  | ADIE  | ADPS2 | ADPS1 | ADPS0 |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var controlRegisterA: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x7A)
        }
        set {
            _volatileRegisterWriteUInt8(0x7A, newValue)
        }
    }

    /// ADEN - ADC Enable
    @inlinable
    @inline(__always)
    public static var enabled: Bool {
        get {
            let flag = (controlRegisterA & 0b10000000) >> UInt8(7)
            return flag == 1
        }
        set {
            controlRegisterA = (controlRegisterA & ~0b10000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(7))
        }
    }

    /// ADSC - ADC Start Conversion
    @inlinable
    @inline(__always)
    public static var converting: Bool {
        get {
            let flag = (controlRegisterA & 0b01000000) >> UInt8(6)
            return flag == 1
        }
        set {
            controlRegisterA = (controlRegisterA & ~0b01000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(6))
        }
    }

    /// ADATE - ADC  Auto Trigger Enable
    @inlinable
    @inline(__always)
    public static var autoTriggerEnabled: Bool {
        get {
            let flag = (controlRegisterA & 0b00100000) >> UInt8(5)
            return flag == 1
        }
        set {
            controlRegisterA = (controlRegisterA & ~0b00100000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(5))
        }
    }

    /// ADIF - ADC Interrupt Flag
    @inlinable
    @inline(__always)
    public static var interruptFlag: Bool {
        get {
            let flag = (controlRegisterA & 0b00010000) >> UInt8(4)
            return flag == 1
        }
        set {
            controlRegisterA = (controlRegisterA & ~0b00010000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(4))
        }
    }

    /// ADIE - ADC Interrupt Enable
    @inlinable
    @inline(__always)
    public static var interruptEnabled: Bool {
        get {
            let flag = (controlRegisterA & 0b00001000) >> UInt8(3)
            return flag == 1
        }
        set {
            controlRegisterA = (controlRegisterA & ~0b00001000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(3))
        }
    }

    /// ADPS - ADC  Prescaler Select Bits
    @inlinable
    @inline(__always)
    public static var prescaler: AnalogPrescalerSelection {
        get {
            let mode = (controlRegisterA & 0b00000111) >> UInt8(0)
            return AnalogPrescalerSelection.init(rawValue: mode) ?? .divide2
        }
        set {
            controlRegisterA = (controlRegisterA & ~0b00000111) | (newValue.rawValue & 0b00000111)
        }
    }

    /// ADCSRB – The ADC Control and Status register B
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x7B)       |   -   | ACME  |   -   |   -   |   -   | ADTS2 | ADTS1 | ADTS0 |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |   R   |  R/W  |   R   |   R   |   R   |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var controlRegisterB: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x7B)
        }
        set {
            _volatileRegisterWriteUInt8(0x7B, newValue)
        }
    }

    /// ACME -
    @inlinable
    @inline(__always)
    public static var multiplexerEnabled: Bool {
        get {
            let flag = (controlRegisterB & 0b01000000) >> UInt8(6)
            return flag == 1
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b01000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(6))
        }
    }

    /// ADTS - ADC Auto Trigger Source bits
    @inlinable
    @inline(__always)
    public static var autoTriggerSource: AutoTriggerSource {
        get {
            let mode = (controlRegisterB & 0b00000111) >> UInt8(0)
            return AutoTriggerSource.init(rawValue: mode) ?? .freeRunning
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b00000111) | (newValue.rawValue & 0b00000111)
        }
    }

    /// DIDR0 – Digital Input Disable Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x7E)       |   -   |   -   | ADC5D | ADC4D | ADC3D | ADC2D | ADC1D | ADC0D |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |   R   |   R   |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var digitalInputDisableRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x7E)
        }
        set {
            _volatileRegisterWriteUInt8(0x7E, newValue)
        }
    }

    /// ADC5D -
    @inlinable
    @inline(__always)
    public static var digitalInput5Disabled: Bool {
        get {
            let flag = (digitalInputDisableRegister & 0b00100000) >> UInt8(5)
            return flag == 1
        }
        set {
            digitalInputDisableRegister = (digitalInputDisableRegister & ~0b00100000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(5))
        }
    }

    /// ADC4D -
    @inlinable
    @inline(__always)
    public static var digitalInput4Disabled: Bool {
        get {
            let flag = (digitalInputDisableRegister & 0b00010000) >> UInt8(4)
            return flag == 1
        }
        set {
            digitalInputDisableRegister = (digitalInputDisableRegister & ~0b00010000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(4))
        }
    }

    /// ADC3D -
    @inlinable
    @inline(__always)
    public static var digitalInput3Disabled: Bool {
        get {
            let flag = (digitalInputDisableRegister & 0b00001000) >> UInt8(3)
            return flag == 1
        }
        set {
            digitalInputDisableRegister = (digitalInputDisableRegister & ~0b00001000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(3))
        }
    }

    /// ADC2D -
    @inlinable
    @inline(__always)
    public static var digitalInput2Disabled: Bool {
        get {
            let flag = (digitalInputDisableRegister & 0b00000100) >> UInt8(2)
            return flag == 1
        }
        set {
            digitalInputDisableRegister = (digitalInputDisableRegister & ~0b00000100) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(2))
        }
    }

    /// ADC1D -
    @inlinable
    @inline(__always)
    public static var digitalInput1Disabled: Bool {
        get {
            let flag = (digitalInputDisableRegister & 0b00000010) >> UInt8(1)
            return flag == 1
        }
        set {
            digitalInputDisableRegister = (digitalInputDisableRegister & ~0b00000010) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(1))
        }
    }

    /// ADC0D -
    @inlinable
    @inline(__always)
    public static var digitalInput0Disabled: Bool {
        get {
            let flag = (digitalInputDisableRegister & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            digitalInputDisableRegister = (digitalInputDisableRegister & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }
}
