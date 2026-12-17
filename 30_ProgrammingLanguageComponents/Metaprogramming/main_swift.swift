// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_kt.kt (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift has no text macros; a bare swiftc build cannot use Swift macros (they need a package and a macro plugin).
// The program uses the facilities swiftc has alone: a user-defined infix operator, a property wrapper and a result builder.
import Foundation

infix operator **: MultiplicationPrecedence
func ** (base: Double, exp: Double) -> Double { pow(base, exp) }

@propertyWrapper
struct Clamped {
    var value: Int
    let range: ClosedRange<Int>
    init(wrappedValue: Int, _ range: ClosedRange<Int>) { self.range = range; value = min(max(wrappedValue, range.lowerBound), range.upperBound) }
    var wrappedValue: Int {
        get { value }
        set { value = min(max(newValue, range.lowerBound), range.upperBound) }
    }
}

struct Volume { @Clamped(0...10) var level = 5 }

@resultBuilder
struct ListBuilder {
    static func buildBlock(_ parts: String...) -> String { "<ul>" + parts.map { "<li>\($0)</li>" }.joined() + "</ul>" }
}
func html(@ListBuilder _ body: () -> String) -> String { body() }

print(2.0 ** 8.0)
var v = Volume()
v.level = 99
print(v.level)
print(html { "one"; "two" })
