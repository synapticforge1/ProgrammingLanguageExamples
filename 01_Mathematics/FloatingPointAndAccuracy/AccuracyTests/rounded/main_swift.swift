// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// rounded() sends a half away from zero: 2.5 gives 3, -2.5 gives -3. rounded(.toNearestOrEven) is the other choice.
import Foundation

func sciround(_ value: Double, _ sigfigs: Int) -> Double {
    if value == 0 { return 0 }
    let sign: Double = value < 0 ? -1 : 1
    let absValue = abs(value)
    let exponent = Int(floor(log10(absValue) + 1))
    func pow10(_ n: Int) -> Double { pow(10.0, Double(n)) }
    let sigfigp1 = Int(trunc(absValue * pow10(sigfigs - exponent + 1))) -
        Int(trunc(absValue * pow10(sigfigs - exponent))) * 10
    let sigfig = Int(trunc(absValue * pow10(sigfigs - exponent))) -
        Int(trunc(absValue * pow10(sigfigs - exponent - 1))) * 10
    let wholenumber = sigfigp1 == 5 && sigfig % 2 == 0
        ? floor(absValue * pow10(sigfigs - exponent))
        : (absValue * pow10(sigfigs - exponent)).rounded()
    return sign * wholenumber / pow10(sigfigs - exponent)
}

let digt = 10
let numerators: [Double] = [
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
    56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006,
]
for num in numerators {
    print(sciround(num / 9.0, digt))
    if num <= 18 {
        print(sciround(num / 7.0, digt))
    }
}
