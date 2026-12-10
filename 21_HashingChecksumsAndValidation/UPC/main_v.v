// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data and output format. See ATTRIBUTION.md.
const left_digits = {
		"   ## #": 0,
		"  ##  #": 1,
		"  #  ##": 2,
		" #### #": 3,
		" #   ##": 4,
		" ##   #": 5,
		" # ####": 6,
		" ### ##": 7,
		" ## ###": 8,
		"   # ##": 9,
	}
const end_sentinel = "# #"
const mid_sentinel = " # # "
const barcodes = [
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
	]

// right_digits by swapping "#" and " "
fn make_right_digits() map[string]int {
	mut right := map[string]int{}
	mut swapped := []rune{}
	for k, v in left_digits {
		swapped.clear() // clear array
		for ch in k.runes() {
			if ch == `#` { swapped << ` ` }
			else if ch == ` ` { swapped << `#` } 
			else { swapped << ch }
		}
		right[swapped.string()] = v
	}
	return right
}

fn decode(candidate string, right_digits map[string]int) ![]int {
	mut pos, mut sum := 0, 0
	mut output := []int{}
	mut part := candidate[pos..pos + end_sentinel.len]
	if candidate.len < end_sentinel.len { return error("digit") }
	if part != end_sentinel { return error("digit") }
	pos += end_sentinel.len
	for _ in 0 .. 6 {
		if pos + 7 > candidate.len { return error("digit") }
		part = candidate[pos..pos + 7]
		pos += 7
		val := left_digits[part] or { return error("digit") }
		output << val
	}
	if pos + mid_sentinel.len > candidate.len { return error("digit") }
	part = candidate[pos..pos + mid_sentinel.len]
	if part != mid_sentinel { return error("digit") }
	pos += mid_sentinel.len
	for _ in 0 .. 6 {
		if pos + 7 > candidate.len { return error("digit") }
		part = candidate[pos..pos + 7]
		pos += 7
		val := right_digits[part] or { return error("digit") }
		output << val
	}
	if pos + end_sentinel.len > candidate.len { return error("digit") }
	part = candidate[pos..pos + end_sentinel.len]
	if part != end_sentinel { return error("digit") }
	pos += end_sentinel.len
	// validation
	for i, d in output {
		if i % 2 == 0 { sum += d * 3 } 
		else { sum += d }
	}
	if sum % 10 != 0 { return error("checksum") }
	return output
}

fn decode_upc(input string) {
	right_digits := make_right_digits()
	candidate := input.trim_space()
	rev := candidate.runes().reverse().string()
	if out := decode(candidate, right_digits) {
		println(out)
		return
	}
	// try reversed input
	if out := decode(rev, right_digits) {
		println("${out} Upside down")
		return
	}
	// if decoding failed, say why
	decode(rev, right_digits) or {
		kind := if err.msg() == "checksum" { "Invalid checksum" } else { "Invalid digit(s)" }
		println(kind)
		return
	}
}

fn main() {
	for barcode in barcodes {
		decode_upc(barcode)
	}
}
