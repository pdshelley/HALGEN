/// Issues a single `nop` instruction.
@inline(__always)
public func noOperation() {
    _noOpperation()
}

/// Issues a single `nop` instruction.
@available(*, deprecated, renamed: "noOperation()")
@inline(__always)
public func noOpperation() {
    noOperation()
}
