// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A trit is -1 (FALSE), 0 (MAYBE) or 1 (TRUE): and is the minimum, or the maximum, not the negation.
struct Trit {
    let v: Int
    static let falseT = Trit(v: -1)
    static let maybeT = Trit(v: 0)
    static let trueT = Trit(v: 1)

    static prefix func ~ (a: Trit) -> Trit { Trit(v: -a.v) }
    static func & (a: Trit, b: Trit) -> Trit { Trit(v: min(a.v, b.v)) }
    static func | (a: Trit, b: Trit) -> Trit { Trit(v: max(a.v, b.v)) }
    // exclusive-or: the negation of equivalence (the product)
    static func ^ (a: Trit, b: Trit) -> Trit { Trit(v: -(a.v * b.v)) }

    // the operand form pads TRUE to five columns, as the other languages print it
    var pad: String { v == 1 ? "TRUE " : text }
    var text: String { v == 1 ? "TRUE" : (v == -1 ? "FALSE" : "MAYBE") }
}

let values = [Trit.falseT, Trit.trueT, Trit.maybeT]

print("\nTrit logical inverse, '~'")
for a in values { print("  ~\(a.pad) = \((~a).text)") }

print("\nTrit logical and, '&'")
for a in values { for b in values { print("  \(a.pad) & \(b.pad) = \((a & b).text)") } }

print("\nTrit logical or, '|'")
for a in values { for b in values { print("  \(a.pad) | \(b.pad) = \((a | b).text)") } }

print("\nTrit logical exclusive-or, '^'")
for a in values { for b in values { print("  \(a.pad) ^ \(b.pad) = \((a ^ b).text)") } }
