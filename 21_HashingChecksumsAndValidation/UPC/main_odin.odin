// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Transliterated from main_ts.ts (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

LEFT_DIGITS := [10]string{
	"   ## #", "  ##  #", "  #  ##", " #### #", " #   ##",
	" ##   #", " # ####", " ### ##", " ## ###", "   # ##",
}

END_SENTINEL :: "# #"
MID_SENTINEL :: " # # "

// Slice of s at pos with length n, or "" when it runs past the end.
part :: proc(s: string, pos, n: int) -> string {
	if pos + n > len(s) {
		return ""
	}
	return s[pos:pos + n]
}

// Digit for a 7-character part, or -1. Right-hand digits are the left-hand ones with spaces and hashes swapped.
lookup :: proc(p: string, right: bool) -> int {
	if len(p) != 7 {
		return -1
	}
	for i in 0 ..< 10 {
		ok := true
		for j in 0 ..< 7 {
			c := LEFT_DIGITS[i][j]
			if right {
				c = '#' if c == ' ' else ' '
			}
			if p[j] != c {
				ok = false
			}
		}
		if ok {
			return i
		}
	}
	return -1
}

// Decodes candidate into out; n is the number of digits read. Returns true when the checksum holds too.
decode :: proc(candidate: string, out: ^[12]int, n: ^int) -> bool {
	pos := 0
	n^ = 0
	if part(candidate, pos, len(END_SENTINEL)) != END_SENTINEL {
		return false
	}
	pos += len(END_SENTINEL)

	for _ in 0 ..< 6 {
		d := lookup(part(candidate, pos, 7), false)
		if d < 0 {
			return false
		}
		out[n^] = d
		n^ += 1
		pos += 7
	}

	if part(candidate, pos, len(MID_SENTINEL)) != MID_SENTINEL {
		return false
	}
	pos += len(MID_SENTINEL)

	for _ in 0 ..< 6 {
		d := lookup(part(candidate, pos, 7), true)
		if d < 0 {
			return false
		}
		out[n^] = d
		n^ += 1
		pos += 7
	}

	if part(candidate, pos, len(END_SENTINEL)) != END_SENTINEL {
		return false
	}

	sum := 0
	for i in 0 ..< n^ {
		sum += out[i] * 3 if i % 2 == 0 else out[i]
	}
	return sum % 10 == 0
}

print_digits :: proc(digits: [12]int) {
	fmt.print("[")
	for d, i in digits {
		if i > 0 {
			fmt.print(", ")
		}
		fmt.print(d)
	}
	fmt.print("]")
}

decode_upc :: proc(input: string) {
	candidate := strings.trim_space(input)
	result: [12]int
	n: int
	if decode(candidate, &result, &n) {
		print_digits(result)
		fmt.println()
		return
	}

	buf: [256]u8
	l := len(candidate)
	for i in 0 ..< l {
		buf[i] = candidate[l - 1 - i]
	}
	reversed := string(buf[:l])
	result_rev: [12]int
	n_rev: int
	if decode(reversed, &result_rev, &n_rev) {
		print_digits(result_rev)
		fmt.println(" Upside down")
		return
	}
	// the longer partial result decides which message is shown
	final_n := max(n, n_rev)
	if final_n == 12 {
		fmt.println("Invalid checksum")
	} else {
		fmt.println("Invalid digit(s)")
	}
}

main :: proc() {
	barcodes := [?]string{
    "         # #   # ##  #  ## #   ## ### ## ### ## #### # # # ## ##  #   #  ##  ## ###  # ##  ## ### #  # #       ",
    "        # # #   ##   ## # #### #   # ## #   ## #   ## # # # ###  # ###  ##  ## ###  # #  ### ###  # # #         ",
    "         # #    # # #  ###  #   #    # #  #   #    # # # # ## #   ## #   ## #   ##   # # #### ### ## # #         ",
    "       # # ##  ## ##  ##   #  #   #  # ###  # ##  ## # # #   ## ##  #  ### ## ## #   # #### ## #   # #        ",
    "         # # ### ## #   ## ## ###  ##  # ##   #   # ## # # ### #  ## ##  #    # ### #  ## ##  #      # #          ",
    "          # #  #   # ##  ##  #   #   #  # ##  ##  #   # # # # #### #  ##  # #### #### # #  ##  # #### # #         ",
    "         # #  #  ##  ##  # #   ## ##   # ### ## ##   # # # #  #   #   #  #  ### # #    ###  # #  #   # #        ",
    "        # # #    # ##  ##   #  # ##  ##  ### #   #  # # # ### ## ## ### ## ### ### ## #  ##  ### ## # #         ",
    "         # # ### ##   ## # # #### #   ## # #### # #### # # #   #  # ###  #    # ###  # #    # ###  # # #       ",
    "        # # # #### ##   # #### # #   ## ## ### #### # # # #  ### # ###  ###  # # ###  #    # #  ### # #         ",
	}

	for barcode in barcodes {
		decode_upc(barcode)
	}
}
