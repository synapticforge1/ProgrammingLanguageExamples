// Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function cutIt(h: number, w: number): number {
    const dirs: [number, number][] = [[1, 0], [-1, 0], [0, -1], [0, 1]];
    if (h % 2) [h, w] = [w, h];
    if (h % 2) return 0;
    if (w === 1) return 1;
    let count = 0;

    const next = [w + 1, -w - 1, -1, 1];
    const blen = (h + 1) * (w + 1) - 1;
    const grid = new Array(blen + 1).fill(false);

    function walk(y: number, x: number, count: number): number {
        if (!y || y === h || !x || x === w) {
            return count + 1;
        }

        const t = y * (w + 1) + x;
        grid[t] = grid[blen - t] = true;

        if (!grid[t + next[0]]) {
            count = walk(y + dirs[0][0], x + dirs[0][1], count);
        }
        if (!grid[t + next[1]]) {
            count = walk(y + dirs[1][0], x + dirs[1][1], count);
        }
        if (!grid[t + next[2]]) {
            count = walk(y + dirs[2][0], x + dirs[2][1], count);
        }
        if (!grid[t + next[3]]) {
            count = walk(y + dirs[3][0], x + dirs[3][1], count);
        }

        grid[t] = grid[blen - t] = false;
        return count;
    }

    const t = Math.floor(h / 2) * (w + 1) + Math.floor(w / 2);
    if (w % 2) {
        grid[t] = grid[t + 1] = true;
        count = walk(Math.floor(h / 2), Math.floor(w / 2) - 1, count);
        const res = count;
        count = 0;
        count = walk(Math.floor(h / 2) - 1, Math.floor(w / 2), count);
        return res + count * 2;
    } else {
        grid[t] = true;
        count = walk(Math.floor(h / 2), Math.floor(w / 2) - 1, count);
        if (h === w) {
            return count * 2;
        }
        count = walk(Math.floor(h / 2) - 1, Math.floor(w / 2), count);
        return count;
    }
}
    
(function main() {
    for (let w = 1; w < 10; w++) {
        for (let h = 1; h <= w; h++) {
            if (!((w * h) % 2)) {
                console.log(`${w} x ${h}: ${cutIt(w, h)}`);
            }
        }
    }
})();