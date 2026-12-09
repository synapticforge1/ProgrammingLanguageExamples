function cartesianProduct(lists: number[][]): number[][] {
    let res: number[][] = [];
    const listIter = lists[Symbol.iterator]();
    const firstList = listIter.next();
    if (!firstList.done) {
        for (const i of firstList.value) {
            res.push([i]);
        }
    }
    for (const l of listIter) {
        const tmp: number[][] = [];
        for (const r of res) {
            for (const el of l) {
                const tmpEl = [...r];
                tmpEl.push(el);
                tmp.push(tmpEl);
            }
        }
        res = tmp;
    }
    return res;
}

(function main() {
    const cases: number[][][] = [
        [[1, 2], [3, 4]],
        [[3, 4], [1, 2]],
        [[1, 2], []],
        [[], [1, 2]],
        [[1776, 1789], [7, 12], [4, 14, 23], [0, 1]],
        [[1, 2, 3], [30], [500, 100]],
        [[1, 2, 3], [], [500, 100]]
    ];
    for (const case_ of cases) {
        console.log(
            `${case_.map(arr => arr.toString()).join(" x ")}\n${JSON.stringify(cartesianProduct(case_))}\n`
        );
    }
})();