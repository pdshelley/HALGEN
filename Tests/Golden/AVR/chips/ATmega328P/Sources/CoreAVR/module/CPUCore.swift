//===----------------------------------------------------------------------===//
//
// CPUCore.swift
// CoreAVR
//
// Created by Swift AVR Generator on <DATE>.
// Copyright © <YEAR> Paul Shelley. All rights reserved.
//
//===----------------------------------------------------------------------===//




public protocol AVRCPUCore {
    static var statusRegister: UInt8 { get set }
}
public typealias cpuCore = CPUCore

public struct CPUCore: AVRCPUCore {
    /// PRR – Power Reduction Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x64)       | PRTWI |PRTIM2 |PRTIM0 |   -   |PRTIM1 | PRSPI |PRUSART0| PRADC |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |  R/W  |   R   |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var powerReductionRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x64)
        }
        set {
            _volatileRegisterWriteUInt8(0x64, newValue)
        }
    }

    /// PRTWI - Power Reduction TWI
    @inlinable
    @inline(__always)
    public static var powerReductionTwoWireInterface: Bool {
        get {
            let flag = (powerReductionRegister & 0b10000000) >> UInt8(7)
            return flag == 1
        }
        set {
            powerReductionRegister = (powerReductionRegister & ~0b10000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(7))
        }
    }

    /// PRTIM2 - Power Reduction Timer/Counter2
    @inlinable
    @inline(__always)
    public static var powerReductionTimerCounter2: Bool {
        get {
            let flag = (powerReductionRegister & 0b01000000) >> UInt8(6)
            return flag == 1
        }
        set {
            powerReductionRegister = (powerReductionRegister & ~0b01000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(6))
        }
    }

    /// PRTIM0 - Power Reduction Timer/Counter0
    @inlinable
    @inline(__always)
    public static var powerReductionTimerCounter0: Bool {
        get {
            let flag = (powerReductionRegister & 0b00100000) >> UInt8(5)
            return flag == 1
        }
        set {
            powerReductionRegister = (powerReductionRegister & ~0b00100000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(5))
        }
    }

    /// PRTIM1 - Power Reduction Timer/Counter1
    @inlinable
    @inline(__always)
    public static var powerReductionTimerCounter1: Bool {
        get {
            let flag = (powerReductionRegister & 0b00001000) >> UInt8(3)
            return flag == 1
        }
        set {
            powerReductionRegister = (powerReductionRegister & ~0b00001000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(3))
        }
    }

    /// PRSPI - Power Reduction Serial Peripheral Interface
    @inlinable
    @inline(__always)
    public static var powerReductionSerialPeripheralInterface: Bool {
        get {
            let flag = (powerReductionRegister & 0b00000100) >> UInt8(2)
            return flag == 1
        }
        set {
            powerReductionRegister = (powerReductionRegister & ~0b00000100) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(2))
        }
    }

    /// PRUSART0 - Power Reduction USART
    @inlinable
    @inline(__always)
    public static var powerReductionUSART0: Bool {
        get {
            let flag = (powerReductionRegister & 0b00000010) >> UInt8(1)
            return flag == 1
        }
        set {
            powerReductionRegister = (powerReductionRegister & ~0b00000010) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(1))
        }
    }

    /// PRADC - Power Reduction ADC
    @inlinable
    @inline(__always)
    public static var powerReductionAnalogToDigitalConverter: Bool {
        get {
            let flag = (powerReductionRegister & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            powerReductionRegister = (powerReductionRegister & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }

    /// OSCCAL – Oscillator Calibration Value
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x66)       |OSCCAL7|OSCCAL6|OSCCAL5|OSCCAL4|OSCCAL3|OSCCAL2|OSCCAL1|OSCCAL0|
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var oscillatorCalibrationValue: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x66)
        }
        set {
            _volatileRegisterWriteUInt8(0x66, newValue)
        }
    }

    /// OSCCAL - Oscillator Calibration
    @inlinable
    @inline(__always)
    public static var oscillatorCalibration: UInt8 {
        get {
            (oscillatorCalibrationValue & 0b11111111) >> UInt8(0)
        }
        set {
            oscillatorCalibrationValue = (oscillatorCalibrationValue & ~0b11111111) | (newValue & 0b11111111)
        }
    }

    /// CLKPR – Clock Prescale Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x61)       |CLKPCE |   -   |   -   |   -   |CLKPS3 |CLKPS2 |CLKPS1 |CLKPS0 |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |   R   |   R   |   R   |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var clockPrescaleRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x61)
        }
        set {
            _volatileRegisterWriteUInt8(0x61, newValue)
        }
    }

    /// CLKPCE - Clock Prescaler Change Enable
    @inlinable
    @inline(__always)
    public static var clockPrescalerChangeEnable: Bool {
        get {
            let flag = (clockPrescaleRegister & 0b10000000) >> UInt8(7)
            return flag == 1
        }
        set {
            clockPrescaleRegister = (clockPrescaleRegister & ~0b10000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(7))
        }
    }

    /// CLKPS - Clock Prescaler Select Bits
    @inlinable
    @inline(__always)
    public static var clockPrescalerSelectBits: UInt8 {
        get {
            (clockPrescaleRegister & 0b00001111) >> UInt8(0)
        }
        set {
            clockPrescaleRegister = (clockPrescaleRegister & ~0b00001111) | (newValue & 0b00001111)
        }
    }

    /// SREG – Status Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x5F)       |   I   |   T   |   H   |   S   |   V   |   N   |   Z   |   C   |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var statusRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x5F)
        }
        set {
            _volatileRegisterWriteUInt8(0x5F, newValue)
        }
    }

    /// I - Global Interrupt Enable
    @inlinable
    @inline(__always)
    public static var globalInterruptEnable: Bool {
        get {
            let flag = (statusRegister & 0b10000000) >> UInt8(7)
            return flag == 1
        }
        set {
            statusRegister = (statusRegister & ~0b10000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(7))
        }
    }

    /// T - Bit Copy Storage
    @inlinable
    @inline(__always)
    public static var bitCopyStorage: Bool {
        get {
            let flag = (statusRegister & 0b01000000) >> UInt8(6)
            return flag == 1
        }
        set {
            statusRegister = (statusRegister & ~0b01000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(6))
        }
    }

    /// H - Half Carry Flag
    @inlinable
    @inline(__always)
    public static var halfCarryFlag: Bool {
        get {
            let flag = (statusRegister & 0b00100000) >> UInt8(5)
            return flag == 1
        }
        set {
            statusRegister = (statusRegister & ~0b00100000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(5))
        }
    }

    /// S - Sign Bit
    @inlinable
    @inline(__always)
    public static var signBit: Bool {
        get {
            let flag = (statusRegister & 0b00010000) >> UInt8(4)
            return flag == 1
        }
        set {
            statusRegister = (statusRegister & ~0b00010000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(4))
        }
    }

    /// V - Two's Complement Overflow Flag
    @inlinable
    @inline(__always)
    public static var twosComplementOverflowFlag: Bool {
        get {
            let flag = (statusRegister & 0b00001000) >> UInt8(3)
            return flag == 1
        }
        set {
            statusRegister = (statusRegister & ~0b00001000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(3))
        }
    }

    /// N - Negative Flag
    @inlinable
    @inline(__always)
    public static var negativeFlag: Bool {
        get {
            let flag = (statusRegister & 0b00000100) >> UInt8(2)
            return flag == 1
        }
        set {
            statusRegister = (statusRegister & ~0b00000100) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(2))
        }
    }

    /// Z - Zero Flag
    @inlinable
    @inline(__always)
    public static var zeroFlag: Bool {
        get {
            let flag = (statusRegister & 0b00000010) >> UInt8(1)
            return flag == 1
        }
        set {
            statusRegister = (statusRegister & ~0b00000010) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(1))
        }
    }

    /// C - Carry Flag
    @inlinable
    @inline(__always)
    public static var carryFlag: Bool {
        get {
            let flag = (statusRegister & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            statusRegister = (statusRegister & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }

    /// SP – Stack Pointer
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x5D)       |                              SP                               |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var stackPointerL: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x5D)
        }
        set {
            _volatileRegisterWriteUInt8(0x5D, newValue)
        }
    }

    /// SP – Stack Pointer
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x5E)       |                              SP                               |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var stackPointerH: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x5E)
        }
        set {
            _volatileRegisterWriteUInt8(0x5E, newValue)
        }
    }

    /// SP – Stack Pointer
    @inlinable
    @inline(__always)
    public static var stackPointer: UInt16 {
        get {
            atomic {
                _volatileRegisterReadUInt16(0x5D)
            }
        }
        set {
            atomic {
                _volatileRegisterWriteUInt16(0x5D, newValue)
            }
        }
    }

    /// SPMCSR – Store Program Memory Control and Status Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x57)       | SPMIE | RWWSB | SIGRD |RWWSRE |BLBSET | PGWRT | PGERS | SPMEN |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var storeProgramMemoryControlAndStatusRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x57)
        }
        set {
            _volatileRegisterWriteUInt8(0x57, newValue)
        }
    }

    /// SPMIE - SPM Interrupt Enable
    @inlinable
    @inline(__always)
    public static var storeProgramMemoryInterruptEnable: Bool {
        get {
            let flag = (storeProgramMemoryControlAndStatusRegister & 0b10000000) >> UInt8(7)
            return flag == 1
        }
        set {
            storeProgramMemoryControlAndStatusRegister = (storeProgramMemoryControlAndStatusRegister & ~0b10000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(7))
        }
    }

    /// RWWSB - Read-While-Write Section Busy
    @inlinable
    @inline(__always)
    public static var readWhileWriteSectionBusy: Bool {
        get {
            let flag = (storeProgramMemoryControlAndStatusRegister & 0b01000000) >> UInt8(6)
            return flag == 1
        }
        set {
            storeProgramMemoryControlAndStatusRegister = (storeProgramMemoryControlAndStatusRegister & ~0b01000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(6))
        }
    }

    /// SIGRD - Signature Row Read
    @inlinable
    @inline(__always)
    public static var signatureRowRead: Bool {
        get {
            let flag = (storeProgramMemoryControlAndStatusRegister & 0b00100000) >> UInt8(5)
            return flag == 1
        }
        set {
            storeProgramMemoryControlAndStatusRegister = (storeProgramMemoryControlAndStatusRegister & ~0b00100000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(5))
        }
    }

    /// RWWSRE - Read-While-Write section read enable
    @inlinable
    @inline(__always)
    public static var readWhileWriteSectionReadEnable: Bool {
        get {
            let flag = (storeProgramMemoryControlAndStatusRegister & 0b00010000) >> UInt8(4)
            return flag == 1
        }
        set {
            storeProgramMemoryControlAndStatusRegister = (storeProgramMemoryControlAndStatusRegister & ~0b00010000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(4))
        }
    }

    /// BLBSET - Boot Lock Bit Set
    @inlinable
    @inline(__always)
    public static var bootLockBitSet: Bool {
        get {
            let flag = (storeProgramMemoryControlAndStatusRegister & 0b00001000) >> UInt8(3)
            return flag == 1
        }
        set {
            storeProgramMemoryControlAndStatusRegister = (storeProgramMemoryControlAndStatusRegister & ~0b00001000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(3))
        }
    }

    /// PGWRT - Page Write
    @inlinable
    @inline(__always)
    public static var pageWrite: Bool {
        get {
            let flag = (storeProgramMemoryControlAndStatusRegister & 0b00000100) >> UInt8(2)
            return flag == 1
        }
        set {
            storeProgramMemoryControlAndStatusRegister = (storeProgramMemoryControlAndStatusRegister & ~0b00000100) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(2))
        }
    }

    /// PGERS - Page Erase
    @inlinable
    @inline(__always)
    public static var pageErase: Bool {
        get {
            let flag = (storeProgramMemoryControlAndStatusRegister & 0b00000010) >> UInt8(1)
            return flag == 1
        }
        set {
            storeProgramMemoryControlAndStatusRegister = (storeProgramMemoryControlAndStatusRegister & ~0b00000010) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(1))
        }
    }

    /// SPMEN - Store Program Memory
    @inlinable
    @inline(__always)
    public static var storeProgramMemory: Bool {
        get {
            let flag = (storeProgramMemoryControlAndStatusRegister & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            storeProgramMemoryControlAndStatusRegister = (storeProgramMemoryControlAndStatusRegister & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }

    /// MCUCR – MCU Control Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x55)       |   -   | BODS  | BODSE |  PUD  |   -   |   -   | IVSEL | IVCE  |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |   R   |  R/W  |  R/W  |  R/W  |   R   |   R   |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var mcuControlRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x55)
        }
        set {
            _volatileRegisterWriteUInt8(0x55, newValue)
        }
    }

    /// BODS - BOD Sleep
    @inlinable
    @inline(__always)
    public static var bodSleep: Bool {
        get {
            let flag = (mcuControlRegister & 0b01000000) >> UInt8(6)
            return flag == 1
        }
        set {
            mcuControlRegister = (mcuControlRegister & ~0b01000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(6))
        }
    }

    /// BODSE - BOD Sleep Enable
    @inlinable
    @inline(__always)
    public static var bodSleepEnable: Bool {
        get {
            let flag = (mcuControlRegister & 0b00100000) >> UInt8(5)
            return flag == 1
        }
        set {
            mcuControlRegister = (mcuControlRegister & ~0b00100000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(5))
        }
    }

    /// PUD -
    /// See ATmega328P Datasheet Section 14.4.1.
    /// When this bit is written to one, the pull-ups in the I/O ports are disabled even if the DDxn and PORTxn registers are configured to enable them.
    /// Writing zero allows individual port pull-ups to be enabled by their PORTxn bits when the pins are configured as inputs.
    @inlinable
    @inline(__always)
    public static var pullUpDisable: Bool {
        get {
            let flag = (mcuControlRegister & 0b00010000) >> UInt8(4)
            return flag == 1
        }
        set {
            mcuControlRegister = (mcuControlRegister & ~0b00010000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(4))
        }
    }

    /// IVSEL -
    /// See ATmega328P Datasheet Section 12.5.1.
    /// When this bit is cleared, the Interrupt Vectors are placed at the start of Flash memory. When set, the Interrupt Vectors are moved to the beginning of the Boot Loader section.
    /// Changing this bit requires the timed IVCE sequence: write IVCE to one, then within four cycles write IVSEL to the desired value while writing IVCE to zero.
    @inlinable
    @inline(__always)
    public static var interruptVectorSelect: Bool {
        get {
            let flag = (mcuControlRegister & 0b00000010) >> UInt8(1)
            return flag == 1
        }
        set {
            mcuControlRegister = (mcuControlRegister & ~0b00000010) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(1))
        }
    }

    /// IVCE -
    /// See ATmega328P Datasheet Section 12.5.1.
    /// Writing this bit to one enables changing IVSEL. The bit is cleared by hardware four cycles after it is written or when IVSEL is written.
    /// Interrupts are automatically disabled during this sequence; the I-bit in SREG is not affected.
    @inlinable
    @inline(__always)
    public static var interruptVectorChangeEnable: Bool {
        get {
            let flag = (mcuControlRegister & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            mcuControlRegister = (mcuControlRegister & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }

    /// MCUSR – MCU Status Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x54)       |   -   |   -   |   -   |   -   | WDRF  | BORF  | EXTRF | PORF  |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |   R   |   R   |   R   |   R   |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var mcuStatusRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x54)
        }
        set {
            _volatileRegisterWriteUInt8(0x54, newValue)
        }
    }

    /// WDRF - Watchdog Reset Flag
    @inlinable
    @inline(__always)
    public static var watchdogResetFlag: Bool {
        get {
            let flag = (mcuStatusRegister & 0b00001000) >> UInt8(3)
            return flag == 1
        }
        set {
            mcuStatusRegister = (mcuStatusRegister & ~0b00001000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(3))
        }
    }

    /// BORF - Brown-out Reset Flag
    @inlinable
    @inline(__always)
    public static var brownOutResetFlag: Bool {
        get {
            let flag = (mcuStatusRegister & 0b00000100) >> UInt8(2)
            return flag == 1
        }
        set {
            mcuStatusRegister = (mcuStatusRegister & ~0b00000100) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(2))
        }
    }

    /// EXTRF - External Reset Flag
    @inlinable
    @inline(__always)
    public static var externalResetFlag: Bool {
        get {
            let flag = (mcuStatusRegister & 0b00000010) >> UInt8(1)
            return flag == 1
        }
        set {
            mcuStatusRegister = (mcuStatusRegister & ~0b00000010) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(1))
        }
    }

    /// PORF - Power-on reset flag
    @inlinable
    @inline(__always)
    public static var powerOnResetFlag: Bool {
        get {
            let flag = (mcuStatusRegister & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            mcuStatusRegister = (mcuStatusRegister & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }

    /// SMCR – Sleep Mode Control Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x53)       |   -   |   -   |   -   |   -   |  SM2  |  SM1  |  SM0  |  SE   |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |   R   |   R   |   R   |   R   |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var sleepModeControlRegister: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x53)
        }
        set {
            _volatileRegisterWriteUInt8(0x53, newValue)
        }
    }

    /// SM - Sleep Mode Select Bits
    @inlinable
    @inline(__always)
    public static var sleepModeSelectBits: UInt8 {
        get {
            (sleepModeControlRegister & 0b00001110) >> UInt8(1)
        }
        set {
            sleepModeControlRegister = (sleepModeControlRegister & ~0b00001110) | ((newValue & 0b00000111) << UInt8(1))
        }
    }

    /// SE - Sleep Enable
    @inlinable
    @inline(__always)
    public static var sleepEnable: Bool {
        get {
            let flag = (sleepModeControlRegister & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            sleepModeControlRegister = (sleepModeControlRegister & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }

    /// GPIOR2 – General Purpose I/O Register 2
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x4B)       |                            GPIOR2                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var generalPurposeIORegister2: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x4B)
        }
        set {
            _volatileRegisterWriteUInt8(0x4B, newValue)
        }
    }

    /// GPIOR1 – General Purpose I/O Register 1
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x4A)       |                            GPIOR1                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var generalPurposeIORegister1: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x4A)
        }
        set {
            _volatileRegisterWriteUInt8(0x4A, newValue)
        }
    }

    /// GPIOR0 – General Purpose I/O Register 0
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0x3E)       |                            GPIOR0                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var generalPurposeIORegister0: UInt8 {
        get {
            _volatileRegisterReadUInt8(0x3E)
        }
        set {
            _volatileRegisterWriteUInt8(0x3E, newValue)
        }
    }
}