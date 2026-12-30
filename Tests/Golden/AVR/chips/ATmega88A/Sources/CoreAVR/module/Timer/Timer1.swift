//===----------------------------------------------------------------------===//
//
// Timer1.swift
// CoreAVR
//
// Created by Swift AVR Generator on <DATE>.
// Copyright © <YEAR> Paul Shelley. All rights reserved.
//
//===----------------------------------------------------------------------===//


public typealias timer1 = Timer1

public struct Timer1: Timer16Bit {
    /// TIMSK1 – Timer/Counter Interrupt Mask Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x6F)       |   -   |   -   | ICIE1 |   -   |   -   |OCIE1B |OCIE1A | TOIE1 |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |   R   |   R   |  R/W  |   R   |   R   |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var interruptMaskRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x6F)
        }
        set {
            _volatileRegisterWriteUInt8(0x6F, newValue)
        }
    }

    /// ICIE1 - Timer/Counter1 Input Capture Interrupt Enable
    @inlinable
    @inline(__always)
    public static var inputCaptureInterruptEnable: Bool {
        get {
            let flag = (interruptMaskRegister & 0b00100000) >> UInt8(5)
            return flag == 1
        }
        set {
            interruptMaskRegister = (interruptMaskRegister & ~0b00100000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(5))
        }
    }

    /// OCIE1B - Timer/Counter1 Output CompareB Match Interrupt Enable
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

    /// OCIE1A - Timer/Counter1 Output CompareA Match Interrupt Enable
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

    /// TOIE1 - Timer/Counter1 Overflow Interrupt Enable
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

    /// TIFR1 – Timer/Counter Interrupt Flag register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x36)       |   -   |   -   | ICF1  |   -   |   -   | OCF1B | OCF1A | TOV1  |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |   R   |   R   |  R/W  |   R   |   R   |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var interruptFlagRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x36)
        }
        set {
            _volatileRegisterWriteUInt8(0x36, newValue)
        }
    }

    /// ICF1 - Input Capture Flag 1
    @inlinable
    @inline(__always)
    public static var inputCaptureFlag: Bool {
        get {
            let flag = (interruptFlagRegister & 0b00100000) >> UInt8(5)
            return flag == 1
        }
        set {
            interruptFlagRegister = (interruptFlagRegister & ~0b00100000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(5))
        }
    }

    /// OCF1B - Output Compare Flag 1B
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

    /// OCF1A - Output Compare Flag 1A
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

    /// TOV1 - Timer/Counter1 Overflow Flag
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

    /// TCCR1A – Timer/Counter1 Control Register A
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x80)       |COM1A1 |COM1A0 |COM1B1 |COM1B0 |   -   |   -   | WGM11 | WGM10 |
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
            _volatileRegisterReadUInt8(0x80)
        }
        set {
            _volatileRegisterWriteUInt8(0x80, newValue)
        }
    }

    /// COM1A - Compare Output Mode 1A, bits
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

    /// COM1B - Compare Output Mode 1B, bits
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

    /// WGM1 - Waveform Generation Mode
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

    /// TCCR1B – Timer/Counter1 Control Register B
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x81)       | ICNC1 | ICES1 |   -   | WGM11 | WGM10 | CS12  | CS11  | CS10  |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |   R   |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var controlRegisterB: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x81)
        }
        set {
            _volatileRegisterWriteUInt8(0x81, newValue)
        }
    }

    /// ICNC1 - Input Capture 1 Noise Canceler
    @inlinable
    @inline(__always)
    public static var inputCaptureNoiseCanceler: Bool {
        get {
            let flag = (controlRegisterB & 0b10000000) >> UInt8(7)
            return flag == 1
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b10000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(7))
        }
    }

    /// ICES1 - Input Capture 1 Edge Select
    @inlinable
    @inline(__always)
    public static var inputCaptureEdgeSelect: Bool {
        get {
            let flag = (controlRegisterB & 0b01000000) >> UInt8(6)
            return flag == 1
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b01000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(6))
        }
    }

    /// WGM1 - Waveform Generation Mode
    @inlinable
    @inline(__always)
    public static var waveformGenerationMode: Timer8Bit.WaveformGenerationMode {
        get {
            let mode = (controlRegisterB & 0b00011000) >> UInt8(3)
            return Timer8Bit.WaveformGenerationMode.init(rawValue: mode) ?? .normal
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b00011000) | ((newValue.rawValue & 0b00000011) << UInt8(3))
        }
    }

    /// ```
    /// |------|------|------|------|---------------------------------|
    /// | Mode | CS12 | CS11 | CS10 | Description                     |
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

    /// CS1 - Prescaler source of Timer/Counter 1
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

    /// TCCR1C – Timer/Counter1 Control Register C
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x82)       | FOC1A | FOC1B |   -   |   -   |   -   |   -   |   -   |   -   |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |   R   |   R   |   R   |   R   |   R   |   R   |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var controlRegisterC: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x82)
        }
        set {
            _volatileRegisterWriteUInt8(0x82, newValue)
        }
    }

    /// FOC1A -
    @inlinable
    @inline(__always)
    public static var forceOutputCompareA: Bool {
        get {
            let flag = (controlRegisterC & 0b10000000) >> UInt8(7)
            return flag == 1
        }
        set {
            controlRegisterC = (controlRegisterC & ~0b10000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(7))
        }
    }

    /// FOC1B -
    @inlinable
    @inline(__always)
    public static var forceOutputCompareB: Bool {
        get {
            let flag = (controlRegisterC & 0b01000000) >> UInt8(6)
            return flag == 1
        }
        set {
            controlRegisterC = (controlRegisterC & ~0b01000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(6))
        }
    }

    /// TCNT1 – Timer/Counter1  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x84)       |                             TCNT1                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var countL: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x84)
        }
        set {
            _volatileRegisterWriteUInt8(0x84, newValue)
        }
    }

    /// TCNT1 – Timer/Counter1  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x85)       |                             TCNT1                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var countH: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x85)
        }
        set {
            _volatileRegisterWriteUInt8(0x85, newValue)
        }
    }

    /// TCNT1 – Timer/Counter1  Bytes
    @inlinable
    @inline(__always)
    public static var count: UInt16 {
        get {
            atomic {
                _volatileRegisterReadUInt16(0x84)
            }
        }
        set {
            atomic {
                _volatileRegisterWriteUInt16(0x84, newValue)
            }
        }
    }

    /// OCR1A – Timer/Counter1 Output Compare Register  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x88)       |                             OCR1A                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var outputCompareRegisterAL: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x88)
        }
        set {
            _volatileRegisterWriteUInt8(0x88, newValue)
        }
    }

    /// OCR1A – Timer/Counter1 Output Compare Register  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x89)       |                             OCR1A                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var outputCompareRegisterAH: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x89)
        }
        set {
            _volatileRegisterWriteUInt8(0x89, newValue)
        }
    }

    /// OCR1A – Timer/Counter1 Output Compare Register  Bytes
    @inlinable
    @inline(__always)
    public static var outputCompareRegisterA: UInt16 {
        get {
            atomic {
                _volatileRegisterReadUInt16(0x88)
            }
        }
        set {
            atomic {
                _volatileRegisterWriteUInt16(0x88, newValue)
            }
        }
    }

    /// OCR1B – Timer/Counter1 Output Compare Register  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x8A)       |                             OCR1B                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var outputCompareRegisterBL: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x8A)
        }
        set {
            _volatileRegisterWriteUInt8(0x8A, newValue)
        }
    }

    /// OCR1B – Timer/Counter1 Output Compare Register  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x8B)       |                             OCR1B                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var outputCompareRegisterBH: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x8B)
        }
        set {
            _volatileRegisterWriteUInt8(0x8B, newValue)
        }
    }

    /// OCR1B – Timer/Counter1 Output Compare Register  Bytes
    @inlinable
    @inline(__always)
    public static var outputCompareRegisterB: UInt16 {
        get {
            atomic {
                _volatileRegisterReadUInt16(0x8A)
            }
        }
        set {
            atomic {
                _volatileRegisterWriteUInt16(0x8A, newValue)
            }
        }
    }

    /// ICR1 – Timer/Counter1 Input Capture Register  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x86)       |                             ICR1                              |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var inputCaptureRegisterL: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x86)
        }
        set {
            _volatileRegisterWriteUInt8(0x86, newValue)
        }
    }

    /// ICR1 – Timer/Counter1 Input Capture Register  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x87)       |                             ICR1                              |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var inputCaptureRegisterH: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x87)
        }
        set {
            _volatileRegisterWriteUInt8(0x87, newValue)
        }
    }

    /// ICR1 – Timer/Counter1 Input Capture Register  Bytes
    @inlinable
    @inline(__always)
    public static var inputCaptureRegister: UInt16 {
        get {
            atomic {
                _volatileRegisterReadUInt16(0x86)
            }
        }
        set {
            atomic {
                _volatileRegisterWriteUInt16(0x86, newValue)
            }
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