# Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

def walk(
    mut grid: List[Bool], nxt: List[Int], blen: Int, h: Int, w: Int, y: Int, x: Int, count: Int
) -> Int:
    if y == 0 or y == h or x == 0 or x == w:
        return count + 1
    var c = count
    var t = y * (w + 1) + x
    grid[t] = True
    grid[blen - t] = True
    if not grid[t + nxt[0]]:
        c = walk(grid, nxt, blen, h, w, y + 1, x, c)
    if not grid[t + nxt[1]]:
        c = walk(grid, nxt, blen, h, w, y - 1, x, c)
    if not grid[t + nxt[2]]:
        c = walk(grid, nxt, blen, h, w, y, x - 1, c)
    if not grid[t + nxt[3]]:
        c = walk(grid, nxt, blen, h, w, y, x + 1, c)
    grid[t] = False
    grid[blen - t] = False
    return c


def cut_it(h0: Int, w0: Int) -> Int:
    var h = h0
    var w = w0
    if h % 2 != 0:
        var tmp = h
        h = w
        w = tmp
    if h % 2 != 0:
        return 0
    if w == 1:
        return 1
    var nxt: List[Int] = [w + 1, -w - 1, -1, 1]
    var blen = (h + 1) * (w + 1) - 1
    var grid = List[Bool]()
    for _ in range(blen + 1):
        grid.append(False)
    var t = h // 2 * (w + 1) + w // 2
    if w % 2 != 0:
        grid[t] = True
        grid[t + 1] = True
        var res = walk(grid, nxt, blen, h, w, h // 2, w // 2 - 1, 0)
        var c2 = walk(grid, nxt, blen, h, w, h // 2 - 1, w // 2, 0)
        return res + c2 * 2
    else:
        grid[t] = True
        var count = walk(grid, nxt, blen, h, w, h // 2, w // 2 - 1, 0)
        if h == w:
            return count * 2
        return walk(grid, nxt, blen, h, w, h // 2 - 1, w // 2, count)


def main():
    for w in range(1, 10):
        for h in range(1, w + 1):
            if (w * h) % 2 == 0:
                print(String(w) + " x " + String(h) + ": " + String(cut_it(w, h)))
