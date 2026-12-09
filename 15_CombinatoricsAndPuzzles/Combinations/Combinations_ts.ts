#! bun run --bun
class Combo<T> {
    private data_len: number;
    private chunk_len: number;
    private min: number;
    private mask: number;
    private data: T[];

    constructor(chunk_len: number, data: T[]) {
        let d_len = data.length;
        let min = Math.pow(2, chunk_len) - 1;
        let max = Math.pow(2, d_len) - Math.pow(2, (d_len - chunk_len));
        this.data_len = d_len;
        this.chunk_len = chunk_len;
        this.min = min;
        this.mask = max;
        this.data = data;
    }

    private get_chunk(): T[] {
        let b = this.mask.toString(2).padStart(this.data_len, '0');
        return Array.from(b)
            .map((e, i) => ({ e, i }))
            .filter(({ e }) => e === '1')
            .map(({ i }) => this.data[i]);
    }

    [Symbol.iterator](): Iterator<T[]> {
        return {
            next: (): IteratorResult<T[]> => {
                while (this.mask >= this.min) {
                    if (this.mask.toString(2).split('1').length - 1 === this.chunk_len) {
                        let res = this.get_chunk();
                        this.mask -= 1;
                        return { value: res, done: false };
                    }
                    this.mask -= 1;
                }
                return { value: null, done: true };
            }
        };
    }
}

function main() {
    let v1 = [1, 2, 3, 4, 5];
    let combo = new Combo(3, v1);
    for (let c of combo) {
        console.log(c);
    }
    let v2 = ["A", "B", "C", "D", "E"];
    combo = new Combo(3, v2);
    for (let c of combo) {
        console.log(c);
    }
}

main();