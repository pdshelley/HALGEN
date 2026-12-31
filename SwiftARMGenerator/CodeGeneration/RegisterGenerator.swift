//
//  RegisterGenerator.swift
//  SwiftARMGenerator
//
//  Created by Friso De Backer on 26/02/2026.
//

import Foundation

enum SVDRegisterWriteBehavior {
    case normal
    case writeOneToClear
}

/// Maps SVD write semantics to the generator's write behavior.
func svdWriteBehavior(for register: SVDRegister) -> SVDRegisterWriteBehavior {
    svdRegisterWriteSemantics(register) == .writeOne ? .writeOneToClear : .normal
}

/// Generates a Swift property for an SVD register and all supported bitfield accessors.
///
/// This mirrors the AVR generator shape: peripheral generators decide which registers
/// to include, while the shared register/bitfield generators do the repetitive source
/// construction from SVD plus supplemental documentation data.
func generateSVDRegister(
    register: SVDRegister,
    baseName: String,
    indentation: Int,
    writeBehavior: SVDRegisterWriteBehavior = .normal,
    registerData: (_ register: SVDRegister) -> SupplementalRegisterData,
    bitfieldData: (_ field: SVDField) -> SupplementalBitfieldData
) -> String {
    guard let addressOffset = register.addressOffset else {
        return ""
    }

    let supplementalRegisterData = registerData(register)
    let variableName = supplementalRegisterData.variableName.isEmpty
        ? svdRegisterVariableName(for: register)
        : supplementalRegisterData.variableName

    let access = supplementalRegisterData.access.isEmpty ? register.access ?? "read-write" : supplementalRegisterData.access
    // Size is validated before generation (svdValidateRegisterSizes).
    let registerSize = register.size ?? 32
    let addressExpression = svdRegisterAddressExpression(baseName: baseName, offset: addressOffset)
    let spaces = String(repeating: " ", count: indentation)
    let registerDocumentationForWriteOnly = svdRegisterDocumentation(
        register: register,
        supplementalData: supplementalRegisterData,
        indentation: indentation
    )

    // Write-only registers get no getter. Swift has no setter-only properties,
    // so they are emitted as a write function.
    if svdAccessIsWriteOnly(access) {
        let write = mmioWriteStatement(
            addressExpression: addressExpression,
            registerSize: registerSize,
            valueExpression: "value"
        )
        return """
        \(registerDocumentationForWriteOnly)
        \(spaces)@inline(__always)
        \(spaces)static func \(writeOnlyFunctionName(variableName))(_ value: UInt32) {
        \(spaces)    \(write)
        \(spaces)}


        """
    }

    let getter = svdIndent(
        buildSVDRegisterGetter(
            addressExpression: addressExpression,
            offset: addressOffset,
            registerSize: registerSize
        ),
        by: indentation + 4
    )
    let setter = svdAccessIsReadOnly(access) ? "" : svdIndent(
        buildSVDRegisterSetter(
            addressExpression: addressExpression,
            offset: addressOffset,
            registerSize: registerSize,
            writeBehavior: writeBehavior
        ),
        by: indentation + 4
    )
    let registerDocumentation = svdRegisterDocumentation(
        register: register,
        supplementalData: supplementalRegisterData,
        indentation: indentation
    )
    let bitfields = generateSVDBitfieldAccessors(
        register: register,
        parentExpression: variableName,
        indentation: indentation,
        writeBehavior: writeBehavior,
        bitfieldData: bitfieldData
    )

    return """
    \(registerDocumentation)
    \(spaces)@inline(__always)
    \(spaces)static var \(variableName): UInt32 {
    \(getter)
    \(setter)
    \(spaces)}

    \(bitfields)
    """
}

func buildSVDRegisterGetter(addressExpression: String, offset: UInt64, registerSize: Int) -> String {
    """
    get {
        \(mmioReadExpression(addressExpression: addressExpression, registerSize: registerSize))
    }
    """
}

func upperCamel(_ name: String) -> String {
    guard let first = name.first else { return name }
    return first.uppercased() + name.dropFirst()
}

/// Name of the write function emitted for a write-only register. Names that
/// already start with "write" (PORT writeConfiguration) are used as they are.
func writeOnlyFunctionName(_ variableName: String) -> String {
    variableName.hasPrefix("write") ? variableName : "write" + upperCamel(variableName)
}

func buildSVDRegisterSetter(
    addressExpression: String,
    offset: UInt64,
    registerSize: Int,
    writeBehavior: SVDRegisterWriteBehavior
) -> String {
    if writeBehavior == .writeOneToClear {
        return buildSVDDirectRegisterSetter(
            addressExpression: addressExpression,
            offset: offset,
            registerSize: registerSize
        )
    }

    switch registerSize {
    case 8:
        return """
        set {
            \(mmioWriteStatement(addressExpression: addressExpression, registerSize: 8, valueExpression: "newValue"))
        }
        """
    case 16:
        return """
        set {
            \(mmioWriteStatement(addressExpression: addressExpression, registerSize: 16, valueExpression: "newValue"))
        }
        """
    default:
        return """
        set {
            \(mmioWriteStatement(addressExpression: addressExpression, registerSize: 32, valueExpression: "newValue"))
        }
        """
    }
}

func buildSVDDirectRegisterSetter(addressExpression: String, offset: UInt64, registerSize: Int) -> String {
    switch registerSize {
    case 8:
        return """
        set {
            \(mmioWriteStatement(addressExpression: addressExpression, registerSize: 8, valueExpression: "newValue"))
        }
        """
    case 16:
        return """
        set {
            \(mmioWriteStatement(addressExpression: addressExpression, registerSize: 16, valueExpression: "newValue"))
        }
        """
    default:
        return """
        set {
            \(mmioWriteStatement(addressExpression: addressExpression, registerSize: 32, valueExpression: "newValue"))
        }
        """
    }
}

func svdRegisterAddressExpression(baseName: String, offset: UInt64) -> String {
    guard offset != 0 else {
        return baseName
    }

    return "\(baseName) + \(hexLiteral(offset))"
}

func svdAddressExpressionBase(_ addressExpression: String) -> String {
    String(addressExpression.split(separator: "+", maxSplits: 1).first ?? Substring(addressExpression))
        .trimmingCharacters(in: .whitespaces)
}

func svdIndent(_ text: String, by spaces: Int) -> String {
    let prefix = String(repeating: " ", count: spaces)

    return text
        .split(separator: "\n", omittingEmptySubsequences: false)
        .map { line in
            line.isEmpty ? "" : prefix + line
        }
        .joined(separator: "\n")
}

func svdAccessIsReadOnly(_ access: String?) -> Bool {
    switch access?.lowercased() {
    case "read-only", "r":
        return true
    default:
        return false
    }
}

func svdRegisterDocumentation(
    register: SVDRegister,
    supplementalData: SupplementalRegisterData,
    indentation: Int
) -> String {
    if supplementalData.isMissing == false,
       supplementalData.documentation.isEmpty == false {
        return svdIndent(makeDocumentationComment(body: supplementalData.documentation), by: indentation) + "\n"
    }

    let description = register.description ?? register.name
    var lines = ["/// \(description) - \(register.name)"]

    for field in register.fields {
        guard let fieldDescription = field.description else {
            continue
        }

        lines.append("/// \(field.name): \(fieldDescription)")
    }

    return svdIndent(lines.joined(separator: "\n"), by: indentation) + "\n"
}

func svdRegisterVariableName(for register: SVDRegister) -> String {
    swiftMemberIdentifier(from: register.displayName ?? register.name)
}
