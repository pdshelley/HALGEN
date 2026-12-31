//
//  Port.swift
//  SAMD21
//
//  Static support emitted by Swift ARM Generator.
//  ARM generator by Friso De Backer.
//
protocol PartialPort {
    associatedtype PortType: BinaryInteger
    static var dataRegister: PortType { get set }
    static var inputAddress: PortType { get }
}

protocol Port: PartialPort {
    static var dataDirection: PortType { get set }
}

protocol Bit {
    associatedtype BitType: BinaryInteger
    associatedtype PinMaskType: BinaryInteger
    static var bit: BitType { get }
}

extension Bit {
    @inline(__always)
    static var pinSetMask: PinMaskType {
        1 << bit
    }

    @inline(__always)
    static var pinClearMask: PinMaskType {
        ~(1 << bit)
    }

    @inline(__always)
    static var pinDirectionSetMask: PinMaskType {
        1 << bit
    }

    @inline(__always)
    static var pinDirectionClearMask: PinMaskType {
        ~(1 << bit)
    }

    @inline(__always)
    static var pinGetMask: PinMaskType {
        1 << bit
    }
}

protocol PartialPortPin {
    associatedtype PinPartialPort: PartialPort
    associatedtype PinBit: Bit

    static func setValue(_ value: DigitalValue)
    static func value() -> DigitalValue
}

enum DataDirectionFlag: UInt32 {
    case input, output
}

protocol PortPin: PartialPortPin where PinPartialPort == PinPort {
    associatedtype PinPort: Port
    static func setDataDirection(_ direction: DataDirectionFlag)
}

extension PartialPortPin where PinPartialPort.PortType == PinBit.PinMaskType {
    @inline(__always)
    static func setValue(_ value: DigitalValue) {
        if value == .high {
            PinPartialPort.dataRegister |= PinBit.pinSetMask
        } else {
            PinPartialPort.dataRegister &= PinBit.pinClearMask
        }
    }

    @inline(__always)
    static func value() -> DigitalValue {
        DigitalValue(PinPartialPort.inputAddress & PinBit.pinGetMask != 0)
    }
}

extension PortPin where PinPort.PortType == PinBit.PinMaskType {
    @inline(__always)
    static func setDataDirection(_ direction: DataDirectionFlag) {
        switch direction {
        case .input:
            PinPort.dataDirection &= PinBit.pinDirectionClearMask
        case .output:
            PinPort.dataDirection |= PinBit.pinDirectionSetMask
        }
    }
}

// Ports that expose dedicated set/clear registers (e.g. SAMD21 DIRSET/DIRCLR, OUTSET/OUTCLR).
// Conforming types get overriding implementations that avoid read-modify-write.
protocol AtomicPort: Port {
    static var dataDirectionSet: PortType { get set }
    static var dataDirectionClear: PortType { get set }
    static var dataRegisterSet: PortType { get set }
    static var dataRegisterClear: PortType { get set }
}

extension PortPin where PinPort: AtomicPort, PinPort.PortType == PinBit.PinMaskType {
    @inline(__always)
    static func setValue(_ value: DigitalValue) {
        if value == .high {
            PinPort.dataRegisterSet = PinBit.pinSetMask
        } else {
            PinPort.dataRegisterClear = PinBit.pinSetMask
        }
    }

    @inline(__always)
    static func setDataDirection(_ direction: DataDirectionFlag) {
        switch direction {
        case .input:
            PinPort.dataDirectionClear = PinBit.pinSetMask
        case .output:
            PinPort.dataDirectionSet = PinBit.pinSetMask
        }
    }
}

enum DigitalPin<_Port: Port, _Bit: Bit>: PortPin where _Port.PortType == _Bit.PinMaskType {
    typealias PinPort = _Port
    typealias PinPartialPort = _Port
    typealias PinBit = _Bit
}

enum InputOnlyDigitalPin<_Port: PartialPort, _Bit: Bit>: PartialPortPin where _Port.PortType == _Bit.PinMaskType {
    typealias PinPartialPort = _Port
    typealias PinBit = _Bit
}

// bit definitions for AVR
enum Bit0: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 0 }
}

enum Bit1: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 1 }
}

enum Bit2: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 2 }
}

enum Bit3: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 3 }
}

enum Bit4: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 4 }
}

enum Bit5: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 5 }
}

enum Bit6: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 6 }
}

enum Bit7: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 7 }
}

enum Bit8: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 8 }
}

enum Bit9: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 9 }
}

enum Bit10: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 10 }
}

enum Bit11: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 11 }
}

enum Bit12: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 12 }
}

enum Bit13: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 13 }
}

enum Bit14: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 14 }
}

enum Bit15: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 15 }
}

enum Bit16: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 16 }
}

enum Bit17: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 17 }
}

enum Bit18: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 18 }
}

enum Bit19: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 19 }
}

enum Bit20: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 20 }
}

enum Bit21: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 21 }
}

enum Bit22: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 22 }
}

enum Bit23: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 23 }
}

enum Bit24: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 24 }
}

enum Bit25: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 25 }
}

enum Bit26: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 26 }
}

enum Bit27: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 27 }
}

enum Bit28: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 28 }
}

enum Bit29: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 29 }
}

enum Bit30: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 30 }
}

enum Bit31: Bit {
    typealias PinMaskType = UInt32

    @inline(__always)
    static var bit: UInt32 { 31 }
}
