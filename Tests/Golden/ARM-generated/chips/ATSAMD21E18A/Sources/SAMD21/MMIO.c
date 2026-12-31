//
//  MMIO.c
//  SAMD21
//
//  Volatile MMIO primitive used by all generated ARM code.
//  ARM generator by Friso De Backer.
//

#include <stdint.h>

uint8_t halgen_mmio_read_u8(uintptr_t address) {
    return *(volatile uint8_t *)address;
}

uint16_t halgen_mmio_read_u16(uintptr_t address) {
    return *(volatile uint16_t *)address;
}

uint32_t halgen_mmio_read_u32(uintptr_t address) {
    return *(volatile uint32_t *)address;
}

void halgen_mmio_write_u8(uintptr_t address, uint8_t value) {
    *(volatile uint8_t *)address = value;
}

void halgen_mmio_write_u16(uintptr_t address, uint16_t value) {
    *(volatile uint16_t *)address = value;
}

void halgen_mmio_write_u32(uintptr_t address, uint32_t value) {
    *(volatile uint32_t *)address = value;
}
