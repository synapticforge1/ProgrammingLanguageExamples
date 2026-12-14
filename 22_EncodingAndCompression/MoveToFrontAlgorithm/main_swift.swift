// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for current Swift (no String.characters) and the shared test data. See ATTRIBUTION.md.
import Foundation

let alphabet: [Character] = Array("abcdefghijklmnopqrstuvwxyz")

//function to encode the string
func encode(st: String) -> [Int] {
    var array = alphabet
    var num: [Int] = []
    var temp: Character = "a"
    var i1: Int = 0
    for i in st {
        for j in 0...25 {
            if i == array[j] {
                num.append(j)
                temp = array[j]
                i1 = j
                while i1 > 0 {
                    array[i1] = array[i1 - 1]
                    i1 = i1 - 1
                }
                array[0] = temp
                break
            }
        }
    }
    return num
}

func decode(s: [Int]) -> [Character] {
    var st1: [Character] = []
    var alph = alphabet
    var temp1: Character = "a"
    var i2: Int = 0
    for i in 0..<s.count {
        i2 = s[i]
        st1.append(alph[i2])
        temp1 = alph[i2]
        while i2 > 0 {
            alph[i2] = alph[i2 - 1]
            i2 = i2 - 1
        }
        alph[0] = temp1
    }
    return st1
}

for str in ["broood", "bananaaa", "hiphophiphop"] {
    let encarr = encode(st: str)
    let decarr = String(decode(s: encarr))
    let quoted = "'" + str + "'"
    let pad = String(repeating: " ", count: 14 - quoted.count)
    print("\(pad)\(quoted) encodes to [\(encarr.map { String($0) }.joined(separator: ", "))], decodes back to '\(decarr)'")
    precondition(decarr == str, "Whoops!")
}
