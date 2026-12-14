// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
enum Mode {
    case encrypt
    case decrypt
}

class Chaocipher {
    static let L_ALPHABET = "HXUCZVAMDSLKPEFJRIGTWOBNYQ"
    static let R_ALPHABET = "PTLNBQDEOYSFAVZKGJRIHWXUMC"

    private static func indexOf(array: [Character], char: Character) -> Int {
        for i in 0..<array.count {
            if array[i] == char {
                return i
            }
        }
        return -1
    }

    private static func exec(text: String, mode: Mode, showSteps: Bool = false) -> String {
        var left = Array(L_ALPHABET)
        var right = Array(R_ALPHABET)
        var eText = [Character](repeating: " ", count: text.count)
        var temp = [Character](repeating: " ", count: 26)

        let textChars = Array(text)

        if showSteps {
            print("======================================================")
            print("          left:                     right: ")
            print("======================================================")
            print("\(String(left)) \(String(right))\n")
        }
        for i in 0..<text.count {
            let index: Int
            if mode == .encrypt {
                index = indexOf(array: right, char: textChars[i])
                eText[i] = left[index]
            } else {
                index = indexOf(array: left, char: textChars[i])
                eText[i] = right[index]
            }

            // permute left
            temp[0..<(26-index)] = left[index..<26]
            temp[(26-index)..<26] = left[0..<index]
            let store = temp[1]
            temp[1..<13] = temp[2..<14]
            temp[13] = store
            left = temp

            // permute right
            temp[0..<(26-index)] = right[index..<26]
            temp[(26-index)..<26] = right[0..<index]
            let store1 = temp[0]
            temp[0..<25] = temp[1..<26]
            temp[25] = store1
            let store2 = temp[2]
            temp[2..<13] = temp[3..<14]
            temp[13] = store2
            right = temp

            if showSteps {
                print("\(String(left)) \(String(right))")
            }
        }

        return String(eText)
    }

    static func encrypt(text: String, showSteps: Bool = false) -> String {
        return exec(text: text, mode: .encrypt, showSteps: showSteps)
    }

    static func decrypt(text: String, showSteps: Bool = false) -> String {
        return exec(text: text, mode: .decrypt, showSteps: showSteps)
    }
}

// Main program
let plainText = "WELLDONEISBETTERTHANWELLSAID"
print("L: \(Chaocipher.L_ALPHABET)")
print("R: \(Chaocipher.R_ALPHABET)")
print("I: \(plainText)")
let cipherText = Chaocipher.encrypt(text: plainText)
print("O: \(cipherText)\n")
_ = Chaocipher.encrypt(text: plainText, showSteps: true)
let plainText2 = Chaocipher.decrypt(text: cipherText)
print("\nD: \(plainText2)")
