// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Transliterated from main_ts.ts (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let leftDigits: [String: Int] = [
    "   ## #": 0, "  ##  #": 1, "  #  ##": 2, " #### #": 3, " #   ##": 4,
    " ##   #": 5, " # ####": 6, " ### ##": 7, " ## ###": 8, "   # ##": 9,
]

// right-hand digits are the left-hand ones with spaces and hashes swapped
var rightDigits: [String: Int] = [:]
for (k, v) in leftDigits {
    rightDigits[String(k.map { $0 == " " ? "#" : " " })] = v
}

let endSentinel = "# #"
let midSentinel = " # # "

func part(_ s: [Character], _ pos: Int, _ len: Int) -> String {
    return pos + len <= s.count ? String(s[pos..<pos + len]) : ""
}

func decode(_ candidate: String) -> (Bool, [Int]) {
    let c = Array(candidate)
    var pos = 0
    var output: [Int] = []
    if part(c, pos, endSentinel.count) != endSentinel { return (false, output) }
    pos += endSentinel.count

    for _ in 0..<6 {
        guard let d = leftDigits[part(c, pos, 7)] else { return (false, output) }
        output.append(d)
        pos += 7
    }

    if part(c, pos, midSentinel.count) != midSentinel { return (false, output) }
    pos += midSentinel.count

    for _ in 0..<6 {
        guard let d = rightDigits[part(c, pos, 7)] else { return (false, output) }
        output.append(d)
        pos += 7
    }

    if part(c, pos, endSentinel.count) != endSentinel { return (false, output) }

    var sum = 0
    for (i, v) in output.enumerated() { sum += i % 2 == 0 ? v * 3 : v }
    return (sum % 10 == 0, output)
}

func listString(_ a: [Int]) -> String {
    return "[" + a.map { String($0) }.joined(separator: ", ") + "]"
}

func decodeUpc(_ input: String) {
    let candidate = input.trimmingCharacters(in: .whitespaces)
    let (valid, result) = decode(candidate)
    if valid {
        print(listString(result))
        return
    }
    let (validRev, resultRev) = decode(String(candidate.reversed()))
    if validRev {
        print(listString(resultRev) + " Upside down")
    } else if resultRev.count == 12 {
        print("Invalid checksum")
    } else {
        print("Invalid digit(s)")
    }
}

let barcodes = [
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

for barcode in barcodes { decodeUpc(barcode) }
