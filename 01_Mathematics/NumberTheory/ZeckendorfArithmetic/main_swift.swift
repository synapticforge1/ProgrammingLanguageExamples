// Rosetta Code: Zeckendorf arithmetic - https://rosettacode.org/wiki/Zeckendorf_arithmetic
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Zeckendorf: CustomStringConvertible {
    static let dig = ["00", "01", "10"]
    static let dig1 = ["", "1", "10"]

    var dVal = 0
    var dLen = 0

    init(_ x: String = "0") {
        var q = 1
        dLen = (x.utf8.count - 1) / 2
        for ch in x.utf8.reversed() {
            dVal += (Int(ch) - 48) * q
            q *= 2
        }
    }

    private mutating func a(_ n: Int) {
        var i = n
        while true {
            if dLen < i { dLen = i }
            switch (dVal >> (i * 2)) & 3 {
            case 0, 1:
                return
            case 2:
                if (dVal >> ((i + 1) * 2)) & 1 != 1 { return }
                dVal += 1 << (i * 2 + 1)
                return
            default:
                dVal &= ~(3 << (i * 2))
                b((i + 1) * 2)
            }
            i += 1
        }
    }

    private mutating func b(_ pos: Int) {
        if pos == 0 {
            increment()
            return
        }
        if (dVal >> pos) & 1 == 0 {
            dVal += 1 << pos
            a(pos / 2)
            if pos > 1 { a(pos / 2 - 1) }
        } else {
            dVal &= ~(1 << pos)
            b(pos + 1)
            b(pos - (pos > 1 ? 2 : 1))
        }
    }

    private mutating func c(_ pos: Int) {
        if (dVal >> pos) & 1 == 1 {
            dVal &= ~(1 << pos)
            return
        }
        c(pos + 1)
        if pos > 0 {
            b(pos - 1)
        } else {
            increment()
        }
    }

    mutating func increment() {
        dVal += 1
        a(0)
    }

    static func += (lhs: inout Zeckendorf, rhs: Zeckendorf) {
        for gn in 0..<(rhs.dLen + 1) * 2 where (rhs.dVal >> gn) & 1 == 1 {
            lhs.b(gn)
        }
    }

    static func -= (lhs: inout Zeckendorf, rhs: Zeckendorf) {
        for gn in 0..<(rhs.dLen + 1) * 2 where (rhs.dVal >> gn) & 1 == 1 {
            lhs.c(gn)
        }
        while lhs.dLen > 0 && (lhs.dVal >> (lhs.dLen * 2)) & 3 == 0 {
            lhs.dLen -= 1
        }
    }

    static func *= (lhs: inout Zeckendorf, rhs: Zeckendorf) {
        var na = rhs
        var nb = rhs
        var nr = Zeckendorf()
        for i in 0...(lhs.dLen + 1) * 2 {
            if (lhs.dVal >> i) & 1 > 0 { nr += nb }
            let nt = nb
            nb += na
            na = nt
        }
        lhs = nr
    }

    var description: String {
        if dVal == 0 { return "0" }
        var sb = Zeckendorf.dig1[(dVal >> (dLen * 2)) & 3]
        for i in stride(from: dLen - 1, through: 0, by: -1) {
            sb += Zeckendorf.dig[(dVal >> (i * 2)) & 3]
        }
        return sb
    }
}

print("Addition:")
var g = Zeckendorf("10")
for x in ["10", "10", "1001", "1000", "10101"] {
    g += Zeckendorf(x)
    print(g)
}

print("\nSubtraction:")
g = Zeckendorf("1000")
g -= Zeckendorf("101")
print(g)
g = Zeckendorf("10101010")
g -= Zeckendorf("1010101")
print(g)

print("\nMultiplication:")
g = Zeckendorf("1001")
g *= Zeckendorf("101")
print(g)
g = Zeckendorf("101010")
g += Zeckendorf("101")
print(g)
