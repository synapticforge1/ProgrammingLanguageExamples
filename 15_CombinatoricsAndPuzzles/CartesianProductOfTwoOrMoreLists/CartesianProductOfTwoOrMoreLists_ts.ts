#! bun run --bun
function cartesianProduct(lists: number[][]): number[][] {
        let res: number[][] = [];
        let listIter = lists[Symbol.iterator]();
        let firstList = listIter.next().value;
        if (firstList) {
            for (let i of firstList) {
                res.push([i]);
            }
        }
        for (let l of listIter) {
            let tmp: number[][] = [];
            for (let r of res) {
                for (let el of l) {
                    let tmpEl = r.slice();
                    tmpEl.push(el);
                    tmp.push(tmpEl);
                }
            }
            res = tmp;
        }
        return res;
    }
    
    const cases: number[][][] = [
        [[1, 2], [3, 4]],
        [[3, 4], [1, 2]],
        [[1, 2], []],
        [[], [1, 2]],
        [[1776, 1789], [7, 12], [4, 14, 23], [0, 1]],
        [[1, 2, 3], [30], [500, 100]],
        [[1, 2, 3], [], [500, 100]],
    ];
    
    for (let caseItem of cases) {
        console.log(
            `${caseItem.map(c => JSON.stringify(c)).join(" × ")}`,
            `\n${JSON.stringify(cartesianProduct(caseItem))}\n`
        );
    }    