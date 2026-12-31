// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for the shared test data: the BDouble library it uses is not available here, so the exact numbers are a small decimal big integer written below. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).

// unsigned big integer: decimal digits, least significant first, no leading zeros (empty is zero)
struct Big {
    var d: [Int] = []

    static func of(_ v0: Int) -> Big {
        var a = Big()
        var v = v0
        while v > 0 {
            a.d.append(v % 10)
            v /= 10
        }
        return a
    }

    static func fromStr(_ s: String) -> Big {
        var a = Big()
        a.d = s.utf8.reversed().map { Int($0) - 48 }
        a.trim()
        return a
    }

    static func pow10(_ s: Int) -> Big {
        var a = Big()
        a.d = [Int](repeating: 0, count: s) + [1]
        return a
    }

    mutating func trim() {
        while let last = d.last, last == 0 { d.removeLast() }
    }

    var len: Int { d.count }

    mutating func mulSmall(_ k: Int) {
        var carry = 0
        for i in 0..<d.count {
            let v = d[i] * k + carry
            d[i] = v % 10
            carry = v / 10
        }
        while carry > 0 {
            d.append(carry % 10)
            carry /= 10
        }
    }

    func cmp(_ b: Big) -> Int {
        if len != b.len { return len < b.len ? -1 : 1 }
        var i = len - 1
        while i >= 0 {
            if d[i] != b.d[i] { return d[i] < b.d[i] ? -1 : 1 }
            i -= 1
        }
        return 0
    }

    mutating func add(_ b: Big) {
        let n = max(d.count, b.d.count)
        var carry = 0
        for i in 0..<n {
            let v = (i < d.count ? d[i] : 0) + (i < b.d.count ? b.d[i] : 0) + carry
            if i < d.count { d[i] = v % 10 } else { d.append(v % 10) }
            carry = v / 10
        }
        if carry > 0 { d.append(carry) }
    }

    // self -= b, requires self >= b
    mutating func sub(_ b: Big) {
        var borrow = 0
        for i in 0..<d.count {
            let v = d[i] - (i < b.d.count ? b.d[i] : 0) - borrow
            borrow = v < 0 ? 1 : 0
            d[i] = v < 0 ? v + 10 : v
        }
        trim()
    }

    // drops the k lowest digits
    mutating func shr(_ k: Int) {
        if k >= d.count { d = [] } else { d.removeFirst(k) }
    }
}

// num / den with 16 decimals, half up (num, den > 0)
func div16(_ num: Big, _ den: Big) -> String {
    var r = num
    var q0 = 0
    while r.cmp(den) >= 0 {
        r.sub(den)
        q0 += 1
    }
    var f = [Int](repeating: 0, count: 17)
    for i in 0..<17 {
        r.mulSmall(10)
        var d = 0
        while r.cmp(den) >= 0 {
            r.sub(den)
            d += 1
        }
        f[i] = d
    }
    if f[16] >= 5 {
        var i = 15
        while i >= 0 && f[i] == 9 {
            f[i] = 0
            i -= 1
        }
        if i >= 0 { f[i] += 1 } else { q0 += 1 }
    }
    return String(q0) + "." + f[0..<16].map { String($0) }.joined()
}

func padLeft(_ s: String, _ n: Int) -> String {
    String(repeating: " ", count: max(0, n - s.count)) + s
}

func badSequence() {
    // v(n) = M(n) / M(n-1) with M(k+1) = 111 M(k) - 1130 M(k-1) + 3000 M(k-2): the same sequence, in exact integers
    // (M(k) = -N(k) for k >= 2, where N(0) = 1, N(1) = 2, N(2) = -8; M(2), M(3), M(4) = 8, 148, 1388)
    var m = [Big](repeating: Big(), count: 101)
    m[2] = Big.of(8)
    m[3] = Big.of(148)
    m[4] = Big.of(1388)
    for k in 4..<100 {
        var t = m[k - 2]
        t.mulSmall(3000)
        var next = m[k]
        next.mulSmall(111)
        next.add(t)
        t = m[k - 1]
        t.mulSmall(1130)
        next.sub(t)
        m[k + 1] = next
    }
    for n in [3, 4, 5, 6, 7, 8, 20, 30, 50, 100] {
        print("\(padLeft(String(n), 4)) -> \(div16(m[n], m[n - 1]))")
    }
    print("")
}

let e = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351"

// value = m / 10^s, rounded to 500 significant digits, half to even
func round500(_ m: inout Big, _ s: inout Int) {
    if m.len <= 500 { return }
    let k = m.len - 500
    var c: Int
    if m.d[k - 1] != 5 {
        c = m.d[k - 1] > 5 ? 1 : -1
    } else {
        c = 0
        for i in 0..<(k - 1) where m.d[i] != 0 { c = 1 }
    }
    m.shr(k)
    s -= k
    if c > 0 || (c == 0 && m.d[0] % 2 == 1) {
        m.add(Big.of(1))
        if m.len > 500 {
            m.shr(1)
            s -= 1
        }
    }
}

// the balance after the given years as 16-decimal text
func balance(_ years: Int) -> String {
    let digits = e.filter { $0 != "." }
    var s = digits.count - 1
    var neg = false
    var m = Big.fromStr(digits)
    m.sub(Big.pow10(s))
    round500(&m, &s)
    if years >= 1 {
        for year in 1...years {
            m.mulSmall(year)
            round500(&m, &s)
            var p = Big.pow10(s)
            if !neg {
                if m.cmp(p) >= 0 {
                    m.sub(p)
                } else {
                    p.sub(m)
                    m = p
                    neg = true
                }
            } else {
                m.add(p)
            }
            round500(&m, &s)
        }
    }
    // 16 decimals, half up: digits above s - 16, plus one when digit s - 17 is 5 or more
    let roundUp = s - 17 < m.len && m.d[s - 17] >= 5
    m.shr(s - 16)
    if roundUp { m.add(Big.of(1)) }
    var out = ""
    if neg && m.len > 0 { out += "-" }
    let total = max(m.len, 17)
    var i = total - 1
    while i >= 0 {
        out += String(i < m.len ? m.d[i] : 0)
        if i == 16 { out += "." }
        i -= 1
    }
    return out
}

func chaoticBank() {
    print("Bank balance after 25 years =  \(balance(25))")
    print("")
    for year in stride(from: 200, through: 255, by: 5) {
        print("\(year) -> \(balance(year))")
    }
    print("")
}

func rumpFunction() {
    // 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4: 333.75 b^6 = 1335 (b/4) b^5, 5.5 b^8 = 11 (b/2) b^7
    // pos = 333.75 b^6 + 11 a^4 b^2 + 5.5 b^8, neg = a^2 (b^6 + 121 b^4 + 2); pos - neg = -2 here
    let a = 77617
    let b = 33096
    var pos = Big.of(1335 * (b / 4))
    for _ in 0..<5 { pos.mulSmall(b) }
    var t = Big.of(11 * (b / 2))
    for _ in 0..<7 { t.mulSmall(b) }
    pos.add(t)
    t = Big.of(11)
    for _ in 0..<4 { t.mulSmall(a) }
    for _ in 0..<2 { t.mulSmall(b) }
    pos.add(t)
    var neg = Big.of(1)  // b^6
    for _ in 0..<6 { neg.mulSmall(b) }
    t = Big.of(121)
    for _ in 0..<4 { t.mulSmall(b) }
    neg.add(t)
    neg.add(Big.of(2))
    neg.mulSmall(a)
    neg.mulSmall(a)
    // r = neg - pos, so the integer clauses sum to -r and f = -r + a / (2b) = (a - r 2b) / (2b)
    neg.sub(pos)
    neg.mulSmall(2 * b)
    var av = Big.of(a)
    let den = Big.of(2 * b)
    if neg.cmp(av) >= 0 {
        neg.sub(av)
        print("rump(77617, 33096) =  -\(div16(neg, den))")
    } else {
        av.sub(neg)
        print("rump(77617, 33096) =  \(div16(av, den))")
    }
}

badSequence()
chaoticBank()
rumpFunction()
