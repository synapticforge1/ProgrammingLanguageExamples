// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for the standard library only (kernel32 through syscall instead of golang.org/x/crypto/ssh/terminal; prints (width, height), fallback 80 x 25 when stdout is not a console, D65). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"os"
	"syscall"
	"unsafe"
)

type coord struct{ x, y int16 }
type smallRect struct{ left, top, right, bottom int16 }
type consoleScreenBufferInfo struct {
	size              coord
	cursorPosition    coord
	attributes        uint16
	window            smallRect
	maximumWindowSize coord
}

func main() {
	w, h := 80, 25
	proc := syscall.NewLazyDLL("kernel32.dll").NewProc("GetConsoleScreenBufferInfo")
	var info consoleScreenBufferInfo
	r, _, _ := proc.Call(os.Stdout.Fd(), uintptr(unsafe.Pointer(&info)))
	if r != 0 {
		w = int(info.window.right-info.window.left) + 1
		h = int(info.window.bottom-info.window.top) + 1
	}
	fmt.Printf("(%d, %d)\n", w, h)
}
