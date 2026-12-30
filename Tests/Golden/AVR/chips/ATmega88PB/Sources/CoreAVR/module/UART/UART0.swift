//===----------------------------------------------------------------------===//
//
// UART0.swift
// CoreAVR
//
// Created by Swift AVR Generator on <DATE>.
// Copyright © <YEAR> Paul Shelley. All rights reserved.
//
//===----------------------------------------------------------------------===//


public typealias uart0 = UART0

public struct UART0: UARTPort {
    /// UDR0 – USART I/O Data Register
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0xC6)       |                             UDR0                              |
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
            _volatileRegisterReadUInt8(0xC6)
        }
        set {
            _volatileRegisterWriteUInt8(0xC6, newValue)
        }
    }

    /// UCSR0A – USART Control and Status Register A
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0xC0)       | RXC0  | TXC0  | UDRE0 |  FE0  | DOR0  | UPE0  | U2X0  | MPCM0 |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |   R   |  R/W  |   R   |   R   |   R   |   R   |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var controlRegisterA: UInt8 {
        get {
            _volatileRegisterReadUInt8(0xC0)
        }
        set {
            _volatileRegisterWriteUInt8(0xC0, newValue)
        }
    }

    /// RXC0 - USART Receive Complete
    @inlinable
    @inline(__always)
    public static var rxDataAvailable: Bool {
        get {
            let flag = (controlRegisterA & 0b10000000) >> UInt8(7)
            return flag == 1
        }
    }

    /// TXC0 - USART Transmit Complete
    @inlinable
    @inline(__always)
    public static var txComplete: Bool {
        get {
            let flag = (controlRegisterA & 0b01000000) >> UInt8(6)
            return flag == 1
        }
        set {
            controlRegisterA = (controlRegisterA & ~0b01000000) | (((newValue ? 1 : 0) & 0b00000001) << UInt8(6))
        }
    }

    /// UDRE0 - USART Data Register Empty
    @inlinable
    @inline(__always)
    public static var dataRegisterEmpty: Bool {
        get {
            let flag = (controlRegisterA & 0b00100000) >> UInt8(5)
            return flag == 1
        }
    }

    /// FE0 - Framing Error
    @inlinable
    @inline(__always)
    public static var frameError: Bool {
        get {
            let flag = (controlRegisterA & 0b00010000) >> UInt8(4)
            return flag == 1
        }
    }

    /// DOR0 - Data overRun
    @inlinable
    @inline(__always)
    public static var dataOverrun: Bool {
        get {
            let flag = (controlRegisterA & 0b00001000) >> UInt8(3)
            return flag == 1
        }
    }

    /// UPE0 - Parity Error
    @inlinable
    @inline(__always)
    public static var parityError: Bool {
        get {
            let flag = (controlRegisterA & 0b00000100) >> UInt8(2)
            return flag == 1
        }
    }

    /// U2X0 - Double the USART transmission speed
    @inlinable
    @inline(__always)
    public static var asynchronousDoubleSpeedMode: UART.AsynchronousDoubleSpeedMode {
        get {
            let mode = (controlRegisterA & 0b00000010) >> UInt8(1)
            return UART.AsynchronousDoubleSpeedMode.init(rawValue: mode) ?? .off
        }
        set {
            controlRegisterA = (controlRegisterA & ~0b00000010) | ((newValue.rawValue & 0b00000001) << UInt8(1))
        }
    }

    /// MPCM0 - Multi-processor Communication Mode
    @inlinable
    @inline(__always)
    public static var multiProcessorCommunication: Bool {
        get {
            let flag = (controlRegisterA & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            controlRegisterA = (controlRegisterA & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }

    /// UCSR0B – USART Control and Status Register B
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0xC1)       |RXCIE0 |TXCIE0 |UDRIE0 | RXEN0 | TXEN0 |UCSZ02 | RXB80 | TXB80 |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |   R   |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var controlRegisterB: UInt8 {
        get {
            _volatileRegisterReadUInt8(0xC1)
        }
        set {
            _volatileRegisterWriteUInt8(0xC1, newValue)
        }
    }

    /// RXCIE0 - RX Complete Interrupt Enable
    @inlinable
    @inline(__always)
    public static var rxCompleteInterruptEnable: UART.RXCompleteInterruptEnable {
        get {
            let mode = (controlRegisterB & 0b10000000) >> UInt8(7)
            return UART.RXCompleteInterruptEnable.init(rawValue: mode) ?? .off
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b10000000) | ((newValue.rawValue & 0b00000001) << UInt8(7))
        }
    }

    /// TXCIE0 - TX Complete Interrupt Enable
    @inlinable
    @inline(__always)
    public static var txCompleteInterruptEnable: UART.TXCompleteInterruptEnable {
        get {
            let mode = (controlRegisterB & 0b01000000) >> UInt8(6)
            return UART.TXCompleteInterruptEnable.init(rawValue: mode) ?? .off
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b01000000) | ((newValue.rawValue & 0b00000001) << UInt8(6))
        }
    }

    /// UDRIE0 - USART Data register Empty Interrupt Enable
    @inlinable
    @inline(__always)
    public static var dataRegisterEmptyInterruptEnable: UART.DRECompleteInterruptEnable {
        get {
            let mode = (controlRegisterB & 0b00100000) >> UInt8(5)
            return UART.DRECompleteInterruptEnable.init(rawValue: mode) ?? .off
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b00100000) | ((newValue.rawValue & 0b00000001) << UInt8(5))
        }
    }

    /// RXEN0 - Receiver Enable
    @inlinable
    @inline(__always)
    public static var receiverEnable: UART.ReceiverEnable {
        get {
            let mode = (controlRegisterB & 0b00010000) >> UInt8(4)
            return UART.ReceiverEnable.init(rawValue: mode) ?? .off
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b00010000) | ((newValue.rawValue & 0b00000001) << UInt8(4))
        }
    }

    /// TXEN0 - Transmitter Enable
    @inlinable
    @inline(__always)
    public static var transmitterEnable: UART.TransmitterEnable {
        get {
            let mode = (controlRegisterB & 0b00001000) >> UInt8(3)
            return UART.TransmitterEnable.init(rawValue: mode) ?? .off
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b00001000) | ((newValue.rawValue & 0b00000001) << UInt8(3))
        }
    }

    /// UCSZ02 - Character Size - together with UCSZ0 in UCSR0C
    @inlinable
    @inline(__always)
    public static var numberOfDataBits: UART.NumberOfDataBits {
        get {
            let mode = (controlRegisterB & 0b00000100) >> UInt8(2)
            return UART.NumberOfDataBits.init(rawValue: mode) ?? .eight
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b00000100) | ((newValue.rawValue & 0b00000001) << UInt8(2))
        }
    }

    /// RXB80 - Receive Data Bit 8
    @inlinable
    @inline(__always)
    public static var receiveData8thBit: Bool {
        get {
            let flag = (controlRegisterB & 0b00000010) >> UInt8(1)
            return flag == 1
        }
    }

    /// TXB80 - Transmit Data Bit 8
    @inlinable
    @inline(__always)
    public static var transmitData8thBit: Bool {
        get {
            let flag = (controlRegisterB & 0b00000001) >> UInt8(0)
            return flag == 1
        }
        set {
            controlRegisterB = (controlRegisterB & ~0b00000001) | ((newValue ? 1 : 0) & 0b00000001)
        }
    }

    /// UCSR0C – USART Control and Status Register C
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0xC2)       |UMSEL01|UMSEL00| UPM01 | UPM00 | USBS0 |UCSZ01 |UCSZ00 |UCPOL0 |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |  R/W  |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var controlRegisterC: UInt8 {
        get {
            _volatileRegisterReadUInt8(0xC2)
        }
        set {
            _volatileRegisterWriteUInt8(0xC2, newValue)
        }
    }

    /// UMSEL0 - USART Mode Select
    @inlinable
    @inline(__always)
    public static var modeSelect: UART.ModeSelect {
        get {
            let mode = (controlRegisterC & 0b11000000) >> UInt8(6)
            return UART.ModeSelect.init(rawValue: mode) ?? .asynchronous
        }
        set {
            controlRegisterC = (controlRegisterC & ~0b11000000) | ((newValue.rawValue & 0b00000011) << UInt8(6))
        }
    }

    /// UPM0 - Parity Mode Bits
    @inlinable
    @inline(__always)
    public static var parityMode: UART.ParityMode {
        get {
            let mode = (controlRegisterC & 0b00110000) >> UInt8(4)
            return UART.ParityMode.init(rawValue: mode) ?? .disabled
        }
        set {
            controlRegisterC = (controlRegisterC & ~0b00110000) | ((newValue.rawValue & 0b00000011) << UInt8(4))
        }
    }

    /// USBS0 - Stop Bit Select
    @inlinable
    @inline(__always)
    public static var numberOfStopBits: UART.NumberOfStopBits {
        get {
            let mode = (controlRegisterC & 0b00001000) >> UInt8(3)
            return UART.NumberOfStopBits.init(rawValue: mode) ?? .one
        }
        set {
            controlRegisterC = (controlRegisterC & ~0b00001000) | ((newValue.rawValue & 0b00000001) << UInt8(3))
        }
    }

    /// UCSZ0 - Character Size - together with UCSZ2 in UCSR0B
    @inlinable
    @inline(__always)
    public static var numberOfDataBits: UART.NumberOfDataBits {
        get {
            let mode = (controlRegisterC & 0b00000110) >> UInt8(1)
            return UART.NumberOfDataBits.init(rawValue: mode) ?? .eight
        }
        set {
            controlRegisterC = (controlRegisterC & ~0b00000110) | ((newValue.rawValue & 0b00000011) << UInt8(1))
        }
    }

    /// UCPOL0 - Clock Polarity
    @inlinable
    @inline(__always)
    public static var clockPolarity: UART.ClockPolarity {
        get {
            let mode = (controlRegisterC & 0b00000001) >> UInt8(0)
            return UART.ClockPolarity.init(rawValue: mode) ?? .rising
        }
        set {
            controlRegisterC = (controlRegisterC & ~0b00000001) | (newValue.rawValue & 0b00000001)
        }
    }

    /// UCSR0D – USART Control and Status Register D
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0xC3)       | RXSIE |  RXS  | SFDE  |   -   |   -   |   -   |   -   |   -   |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |  R/W  |  R/W  |  R/W  |   R   |   R   |   R   |   R   |   R   |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var controlRegisterD: UInt8 {
        get {
            _volatileRegisterReadUInt8(0xC3)
        }
        set {
            _volatileRegisterWriteUInt8(0xC3, newValue)
        }
    }

    /// RXSIE - RX Start Interrupt Enable
    @inlinable
    @inline(__always)
    public static var receiverStartFrameInterruptEnable:  {
        get {
            let mode = (controlRegisterD & 0b10000000) >> UInt8(7)
            return .init(rawValue: mode) ??
        }
        set {
            controlRegisterD = (controlRegisterD & ~0b10000000) | ((newValue.rawValue & 0b00000001) << UInt8(7))
        }
    }

    /// RXS - RX Start
    @inlinable
    @inline(__always)
    public static var rxStart:  {
        get {
            let mode = (controlRegisterD & 0b01000000) >> UInt8(6)
            return .init(rawValue: mode) ??
        }
        set {
            controlRegisterD = (controlRegisterD & ~0b01000000) | ((newValue.rawValue & 0b00000001) << UInt8(6))
        }
    }

    /// SFDE - Start Frame Detection Enable
    @inlinable
    @inline(__always)
    public static var startFrameDetectionEnable:  {
        get {
            let mode = (controlRegisterD & 0b00100000) >> UInt8(5)
            return .init(rawValue: mode) ??
        }
        set {
            controlRegisterD = (controlRegisterD & ~0b00100000) | ((newValue.rawValue & 0b00000001) << UInt8(5))
        }
    }

    /// UBRR0 – USART Baud Rate Register  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0xC4)       |                             UBRR0                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var baudRateRegisterL: UInt8 {
        get {
            _volatileRegisterReadUInt8(0xC4)
        }
        set {
            _volatileRegisterWriteUInt8(0xC4, newValue)
        }
    }

    /// UBRR0 – USART Baud Rate Register  Bytes
    /// ```
    /// --------------------------------------------------------------------------------
    /// | Bit          |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
    /// --------------------------------------------------------------------------------
    /// | (0xC5)       |                             UBRR0                             |
    /// --------------------------------------------------------------------------------
    /// | Read/Write   |                              R/W                              |
    /// --------------------------------------------------------------------------------
    /// | InitialValue |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |   ?   |
    /// --------------------------------------------------------------------------------
    /// ```
    @inlinable
    @inline(__always)
    public static var baudRateRegisterH: UInt8 {
        get {
            _volatileRegisterReadUInt8(0xC5)
        }
        set {
            _volatileRegisterWriteUInt8(0xC5, newValue)
        }
    }

    /// UBRR0 – USART Baud Rate Register  Bytes
    @inlinable
    @inline(__always)
    public static var baudRateRegister: UInt16 {
        get {
            atomic {
                _volatileRegisterReadUInt16(0xC4)
            }
        }
        set {
            atomic {
                _volatileRegisterWriteUInt16(0xC4, newValue)
            }
        }
    }
}