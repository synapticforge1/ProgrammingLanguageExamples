// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for x64 Windows (D40): VirtualAlloc through syscall instead of cgo and mmap. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"syscall"
	"unsafe"
)

func main() {
	// mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
	code := []byte{0x89, 0xC8, 0x01, 0xD0, 0xC3}
	kernel32 := syscall.NewLazyDLL("kernel32.dll")
	virtualAlloc := kernel32.NewProc("VirtualAlloc")
	virtualFree := kernel32.NewProc("VirtualFree")
	const memCommitReserve = 0x1000 | 0x2000
	const pageExecuteReadWrite = 0x40
	const memRelease = 0x8000
	buf, _, _ := virtualAlloc.Call(0, uintptr(len(code)), memCommitReserve, pageExecuteReadWrite)
	if buf == 0 {
		panic("VirtualAlloc failed")
	}
	copy(unsafe.Slice((*byte)(unsafe.Pointer(buf)), len(code)), code)
	var a, b uintptr = 7, 12
	r, _, _ := syscall.SyscallN(buf, a, b)
	virtualFree.Call(buf, 0, memRelease)
	fmt.Printf("%d\n", int32(r))
}
