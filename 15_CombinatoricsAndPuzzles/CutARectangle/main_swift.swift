// Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
var grid = [UInt8]()
var w = 0, h = 0, len = 0
var cnt = 0
var next = [0, 0, 0, 0]
let dir = [[0, -1], [-1, 0], [0, 1], [1, 0]]

func walk(_ y: Int, _ x: Int) {
    if y == 0 || y == h || x == 0 || x == w {
        cnt += 2
        return
    }

    let t = y * (w + 1) + x
    grid[t] += 1
    grid[len - t] += 1

    for i in 0..<4 {
        if grid[t + next[i]] == 0 {
            walk(y + dir[i][0], x + dir[i][1])
        }
    }

    grid[t] -= 1
    grid[len - t] -= 1
}

@discardableResult
func solve(_ hh: Int, _ ww: Int, _ recur: Bool) -> Int {
    h = hh
    w = ww

    if h & 1 != 0 { swap(&h, &w) }
    if h & 1 != 0 { return 0 }
    if w == 1 { return 1 }
    if w == 2 { return h }
    if h == 2 { return w }

    let cy = h / 2, cx = w / 2

    len = (h + 1) * (w + 1)
    grid = [UInt8](repeating: 0, count: len)
    len -= 1

    next[0] = -1
    next[1] = -w - 1
    next[2] = 1
    next[3] = w + 1

    if recur { cnt = 0 }
    for x in (cx + 1)..<w {
        let t = cy * (w + 1) + x
        grid[t] = 1
        grid[len - t] = 1
        walk(cy - 1, x)
    }
    cnt += 1

    if h == w {
        cnt *= 2
    } else if w & 1 == 0 && recur {
        solve(w, h, false)
    }

    return cnt
}

for y in 1...9 {
    for x in 1...y {
        if x & 1 == 0 || y & 1 == 0 {
            print("\(y) x \(x): \(solve(y, x, true))")
        }
    }
}
