// Declarations of the C volatile MMIO helpers that generated ARM output calls.
// Used by Scripts/check-arm-compile.sh to compile generated ARM code for
// armv6m-none-none-eabi. Consumer projects (e.g. FortyEight) provide the
// implementations in their own support code.
#pragma once
#include <stdint.h>
#include <stddef.h>

extern uint32_t _volatileRegisterReadUInt32(uintptr_t address);
extern uint16_t _volatileRegisterReadUInt16(uintptr_t address);
extern void _volatileRegisterWriteUInt32(uintptr_t address, uint32_t value);
extern void _volatileRegisterWriteUInt16(uintptr_t address, uint16_t value);
