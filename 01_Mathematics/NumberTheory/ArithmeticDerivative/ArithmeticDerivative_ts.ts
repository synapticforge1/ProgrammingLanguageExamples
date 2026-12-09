#!deno run
function primeFactors(n: bigint, factors: bigint[]): void {
        if (n < BigInt(2)) return;
        let count = 0;
        const inc = [4n, 2n, 4n, 2n, 4n, 6n, 2n, 6n];
        while (n % 2n === 0n) {
            factors[count++] = 2n;
            n /= 2n;
        }
        while (n % 3n === 0n) {
            factors[count++] = 3n;
            n /= 3n;
        }
        while (n % 5n === 0n) {
            factors[count++] = 5n;
            n /= 5n;
        }
        for (let k = 7n, i = 0n; k * k <= n;) {
            if (n % k === 0n) {
                factors[count++] = k;
                n /= k;
            } else {
                k += inc[Number(i)];
                i = (i + 1n) % 8n;
            }
        }
        if (n > 1n) {
            factors[count++] = n;
        }
        factors.length = count; // Adjust the array length to the number of found factors
    }
    
    function D(n: number): number {
        if (n < 0) return -D(-n);
        if (n < 2) return 0;
        let length: number;
        let d: number;
        const f: bigint[] = [];
        let g: bigint;
        if (n < 1e19) {
            primeFactors(BigInt(Math.floor(n)), f);
        } else {
            g = BigInt(Math.floor(n / 100));
            primeFactors(g, f);
            f.push(2n, 2n, 5n, 5n);
        }
        length = f.length;
        if (length === 1) return 1;
        if (length === 2) return Number(f[0] + f[1]);
        d = n / Number(f[0]);
        return D(d) * Number(f[0]) + d;
    }
    
    const ad: number[] = new Array(200);
    let n: number, m: number;
    let pow: number;
    for (n = -99; n < 101; ++n) {
        ad[n + 99] = D(n);
    }
    for (n = 0; n < 200; ++n) {
        await Deno.Stdout.write(`${ad[n].toFixed(0).padStart(4, ' ')} `);
        if (!((n + 1) % 10)) await Deno.Stdout.write("\n");
    }
    await Deno.Stdout.write("\n");
    pow = 1;
    for (m = 1; m < 21; ++m) {
        pow *= 10;
        await Deno.Stdout.write(`D(10^${m.toString().padEnd(2, ' ')}) / 7 = ${Math.floor(D(pow) / 7)}\n`);
    }
    
    
    