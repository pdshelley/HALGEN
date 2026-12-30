//===----------------------------------------------------------------------===//
//
// Timer0.swift
// CoreAVR
//
// Created by Swift AVR Generator on <DATE>.
// Copyright © <YEAR> Paul Shelley. All rights reserved.
//
//===----------------------------------------------------------------------===//


public typealias timer0 = Timer0

public struct Timer0: Timer8Bit {
    /// OCR0B – Timer/Counter0 Output Compare Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x48)       |                             OCR0B                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var outputCompareRegisterB: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x48)
        }
        set {
            _volatileRegisterWriteUInt8(0x48, newValue)
        }
    }

    /// OCR0A – Timer/Counter0 Output Compare Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x47)       |                             OCR0A                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var outputCompareRegisterA: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x47)
        }
        set {
            _volatileRegisterWriteUInt8(0x47, newValue)
        }
    }

    /// TCNT0 – Timer/Counter0
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x46)       |                             TCNT0                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var count: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x46)
        }
        set {
            _volatileRegisterWriteUInt8(0x46, newValue)
        }
    }

    /// TCCR0B – Timer/Counter Control Register B
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x45)       | FOC0A | FOC0B |   -   |   -   | WGM02 | CS02  | CS01  | CS00  |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |   R   |   R   |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var controlRegisterB: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x45)
        }
        set {
            _volatileRegisterWriteUInt8(0x45, newValue)
        }
    }

    /// FOC0A - Force Output Compare A
    @inlinable
    @inline(__always)
    public static var forceOutputCompareA: Bool {
        get {
            let flag = (controlRegisterB & 0b10000000) >> UInt8(7)
            return flag == 1
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b10000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(7))
        }
    }

    /// FOC0B - Force Output Compare B
    @inlinable
    @inline(__always)
    public static var forceOutputCompareB: Bool {
        get {
            let flag = (controlRegisterB & 0b01000000) >> UInt8(6)
            return flag == 1
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b01000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(6))
        }
    }

    /// WGM02 -
    @inlinable
    @inline(__always)
    public static var waveformGenerationMode: Timer8Bit.WaveformGenerationMode {
        get {
            let mode = (controlRegisterB & 0b00001000) >> UInt8(3)
            return Timer8Bit.WaveformGenerationMode.init(rawValue: mode) ?? .normal
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b00001000) | ((newValue.rawValue & 0b00000001) << UInt8(3))
        }
    }

    /// ```
    /// |------|------|------|------|---------------------------------|
    /// | Mode | CS02 | CS01 | CS00 | Description                     |
    /// |------|------|------|------|---------------------------------|
    /// |  0   |  0   |  0   |  0   | No Clock Source (Stopped)       |
    /// |------|------|------|------|---------------------------------|
    /// |  1   |  0   |  0   |  1   | Running, No Prescaling          |
    /// |------|------|------|------|---------------------------------|
    /// |  2   |  0   |  1   |  0   | Running, CLK/8                  |
    /// |------|------|------|------|---------------------------------|
    /// |  3   |  0   |  1   |  1   | Running, CLK/64                 |
    /// |------|------|------|------|---------------------------------|
    /// |  4   |  1   |  0   |  0   | Running, CLK/256                |
    /// |------|------|------|------|---------------------------------|
    /// |  5   |  1   |  0   |  1   | Running, CLK/1024               |
    /// |------|------|------|------|---------------------------------|
    /// |  6   |  1   |  1   |  0   | Running, ExtClk Tn Falling Edge |
    /// |------|------|------|------|---------------------------------|
    /// |  7   |  1   |  1   |  1   | Running, ExtClk Tn Rising Edge  |
    /// |------|------|------|------|---------------------------------|
    /// ```
    public enum Prescaling: UInt8 {
        case stopped = 0 // No Clock Source (Stopped)
        case runningWithoutPrescaling = 1 // Running, No Prescaling
        case running8 = 2 // Running, CLK/8
        case running64 = 3 // Running, CLK/64
        case running256 = 4 // Running, CLK/256
        case running1024 = 5 // Running, CLK/1024
        case runningExternalFallingEdge = 6 // Running, ExtClk Tn Falling Edge
        case runningExternalRisingEdge = 7 // Running, ExtClk Tn Rising Edge
    }

    /// CS0 - Clock Select
    @inlinable
    @inline(__always)
    public static var prescaler: Prescaling {
        get {
            let mode = (controlRegisterB & 0b00000111) >> UInt8(0)
            return Prescaling.init(rawValue: mode) ?? .stopped
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b00000111) | (newValue.rawValue & 0b00000111)
        }
    }

    /// TCCR0A – Timer/Counter  Control Register A
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x44)       |COM0A1 |COM0A0 |COM0B1 |COM0B0 |   -   |   -   | WGM01 | WGM00 |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |  R/W  |  R/W  |   R   |   R   |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var controlRegisterA: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x44)
        }
        set {
            _volatileRegisterWriteUInt8(0x44, newValue)
        }
    }

    /// COM0A - Compare Output Mode, Phase Correct PWM Mode
    @inlinable
    @inline(__always)
    public static var compareOutputModeA: Timer.CompareOutputMode {
        get {
            let mode = (controlRegisterA & 0b11000000) >> UInt8(6)
            return Timer.CompareOutputMode.init(rawValue: mode) ?? .normal
        }
        set {
            controlRegisterA = (controlRegisterA & ~0b11000000) | ((newValue.rawValue & 0b00000011) << UInt8(6))
        }
    }

    /// COM0B - Compare Output Mode, Fast PWm
    @inlinable
    @inline(__always)
    public static var compareOutputModeB: Timer.CompareOutputMode {
        get {
            let mode = (controlRegisterA & 0b00110000) >> UInt8(4)
            return Timer.CompareOutputMode.init(rawValue: mode) ?? .normal
        }
        set {
            controlRegisterA = (controlRegisterA & ~0b00110000) | ((newValue.rawValue & 0b00000011) << UInt8(4))
        }
    }

    /// WGM0 - Waveform Generation Mode
    @inlinable
    @inline(__always)
    public static var waveformGenerationMode: Timer8Bit.WaveformGenerationMode {
        get {
            let mode = (controlRegisterA & 0b00000011) >> UInt8(0)
            return Timer8Bit.WaveformGenerationMode.init(rawValue: mode) ?? .normal
        }
        set {
            controlRegisterA = (controlRegisterA & ~0b00000011) | (newValue.rawValue & 0b00000011)
        }
    }

    /// TIMSK0 – Timer/Counter0 Interrupt Mask Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x6E)       |   -   |   -   |   -   |   -   |   -   |OCIE0B |OCIE0A | TOIE0 |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |   R   |   R   |   R   |   R   |   R   |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var interruptMaskRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x6E)
        }
        set {
            _volatileRegisterWriteUInt8(0x6E, newValue)
        }
    }

    /// OCIE0B - Timer/Counter0 Output Compare Match B Interrupt Enable
    @inlinable
    @inline(__always)
    public static var outputCompareMatchBInterruptEnable: Bool {
        get {
            let flag = (interruptMaskRegister & 0b00000100) >> UInt8(2)
            return flag == 1
        }
        set {
            interruptMaskRegister = (interruptMaskRegister & ~0b00000100) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(2))
        }
    }

    /// OCIE0A - Timer/Counter0 Output Compare Match A Interrupt Enable
    @inlinable
    @inline(__always)
    public static var outputCompareMatchAInterruptEnable: Bool {
        get {
            let flag = (interruptMaskRegister & 0b00000010) >> UInt8(1)
            return flag == 1
        }
        set {
            interruptMaskRegister = (interruptMaskRegister & ~0b00000010) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(1))
        }
    }

    /// TOIE0 - Timer/Counter0 Overflow Interrupt Enable
    @inlinable
    @inline(__always)
    public static var overflowInterruptEnable: Bool {
        get {
            let flag = (interruptMaskRegister & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            interruptMaskRegister = (interruptMaskRegister & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }

    /// TIFR0 – Timer/Counter0 Interrupt Flag register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x35)       |   -   |   -   |   -   |   -   |   -   | OCF0B | OCF0A | TOV0  |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |   R   |   R   |   R   |   R   |   R   |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var interruptFlagRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x35)
        }
        set {
            _volatileRegisterWriteUInt8(0x35, newValue)
        }
    }

    /// OCF0B - Timer/Counter0 Output Compare Flag 0B
    @inlinable
    @inline(__always)
    public static var outputCompareFlagB: Bool {
        get {
            let flag = (interruptFlagRegister & 0b00000100) >> UInt8(2)
            return flag == 1
        }
        set {
            interruptFlagRegister = (interruptFlagRegister & ~0b00000100) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(2))
        }
    }

    /// OCF0A - Timer/Counter0 Output Compare Flag 0A
    @inlinable
    @inline(__always)
    public static var outputCompareFlagA: Bool {
        get {
            let flag = (interruptFlagRegister & 0b00000010) >> UInt8(1)
            return flag == 1
        }
        set {
            interruptFlagRegister = (interruptFlagRegister & ~0b00000010) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(1))
        }
    }

    /// TOV0 - Timer/Counter0 Overflow Flag
    @inlinable
    @inline(__always)
    public static var overflowFlag: Bool {
        get {
            let flag = (interruptFlagRegister & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            interruptFlagRegister = (interruptFlagRegister & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }

    /// GTCCR – General Timer/Counter Control Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x43)       |  TSM  |   -   |   -   |   -   |   -   |   -   |   -   |PSRSYNC|
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |   R   |   R   |   R   |   R   |   R   |   R   |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var generalControlRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x43)
        }
        set {
            _volatileRegisterWriteUInt8(0x43, newValue)
        }
    }

    /// TSM - Timer/Counter Synchronization Mode
    @inlinable
    @inline(__always)
    public static var timerSynchronizationMode: Timer.TimerSynchronizationMode {
        get {
            let mode = (generalControlRegister & 0b10000000) >> UInt8(7)
            return Timer.TimerSynchronizationMode.init(rawValue: mode) ?? .disabled
        }
        set {
            generalControlRegister = (generalControlRegister & ~0b10000000) | ((newValue.rawValue & 0b00000001) << UInt8(7))
        }
    }

    /// PSRSYNC - Prescaler Reset Timer/Counter1 and Timer/Counter0
    @inlinable
    @inline(__always)
    public static var prescalerResetSync: Bool {
        get {
            let flag = (generalControlRegister & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            generalControlRegister = (generalControlRegister & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }
}