// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for the standard library only (kernel32 through syscall instead of cgo), a fixed grid and the cursor-relative row; D65: when stdout is not a console it uses the program's own copy of the grid. See ATTRIBUTION.md.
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
	grid := [10]string{
		"T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
		"IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF",
	}
	for _, line := range grid {
		fmt.Println(line)
	}

	c := rune(grid[5][2]) // the program's own copy (D65 fallback)

	// On a real console, read the character back from the screen instead.
	k32 := syscall.NewLazyDLL("kernel32.dll")
	conOut := os.Stdout.Fd()
	var info consoleScreenBufferInfo
	r, _, _ := k32.NewProc("GetConsoleScreenBufferInfo").Call(conOut, uintptr(unsafe.Pointer(&info)))
	if r != 0 {
		x := uint32(2)                                    // column 3
		y := uint32(uint16(info.cursorPosition.y - 10 + 5)) // row 6 of the grid
		pos := x | y<<16
		var ch uint16
		var le uint32
		r, _, _ = k32.NewProc("ReadConsoleOutputCharacterW").Call(conOut, uintptr(unsafe.Pointer(&ch)), 1, uintptr(pos), uintptr(unsafe.Pointer(&le)))
		if r != 0 && le > 0 {
			c = rune(ch)
		}
	}
	fmt.Printf("Character at column 3, row 6 = %c\n", c)
}
