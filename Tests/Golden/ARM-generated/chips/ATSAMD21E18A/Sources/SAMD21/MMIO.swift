//
//  MMIO.swift
//  SAMD21
//
//  Volatile MMIO primitive used by all generated ARM code.
//  ARM generator by Friso De Backer.
//
// Implemented in MMIO.c with volatile 8-, 16- and 32-bit accesses.

@_silgen_name("halgen_mmio_read_u8")
func halgenMMIOReadUInt8(_ address: UInt) -> UInt8

@_silgen_name("halgen_mmio_read_u16")
func halgenMMIOReadUInt16(_ address: UInt) -> UInt16

@_silgen_name("halgen_mmio_read_u32")
func halgenMMIOReadUInt32(_ address: UInt) -> UInt32

@_silgen_name("halgen_mmio_write_u8")
func halgenMMIOWriteUInt8(_ address: UInt, _ value: UInt8)

@_silgen_name("halgen_mmio_write_u16")
func halgenMMIOWriteUInt16(_ address: UInt, _ value: UInt16)

@_silgen_name("halgen_mmio_write_u32")
func halgenMMIOWriteUInt32(_ address: UInt, _ value: UInt32)
