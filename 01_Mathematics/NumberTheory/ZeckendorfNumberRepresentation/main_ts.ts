function* fib(): Generator<number> {
        const memo: number[] = [1, 2];
        while (true) {
            memo.push(memo.reduce((a, b) => a + b));
            yield memo.shift()!;
        }
    }
    
    function sequenceDownFromN(n: number, seqGenerator: () => Generator<number>): number[] {
        const seq: number[] = [];
        for (const s of seqGenerator()) {
            seq.push(s);
            if (s >= n) break;
        }
        return seq.reverse();
    }
    
    function zeckendorf(n: number): number[] {
        if (n === 0) return [0];
        const seq = sequenceDownFromN(n, fib);
        const digits: number[] = [];
        let nleft = n;
        for (const s of seq) {
            if (s <= nleft) {
                digits.push(1);
                nleft -= s;
            } else {
                digits.push(0);
            }
        }
        console.assert(nleft === 0, 'Check all of n is accounted for');
        console.assert(digits.reduce((sum, digit, index) => sum + digit * seq[index], 0) === n, 'Assert digits are correct');
        while (digits[0] === 0) {
            // Remove any zeroes padding L.H.S.
            digits.shift();
        }
        return digits;
    }
    
    (function main() {
        const n = 20;
        console.log(`Fibonacci digit multipliers: ${JSON.stringify(sequenceDownFromN(n, fib))}`);
        for (let i = 0; i <= n; i++) {
            console.log(`${i.toString().padStart(3)}: ${zeckendorf(i).join('').padStart(8)}`);
        }
    }).call()
    
    