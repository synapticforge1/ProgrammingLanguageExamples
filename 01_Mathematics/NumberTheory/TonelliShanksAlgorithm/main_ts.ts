// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
//@ts-ignore
import { modPow } from 'npm:bigint-crypto-utils@3.3.0';

class TonelliShanks {
    private static readonly TWO = 2n;
    private static readonly FOUR = 4n;

    public static legendre(a: bigint, p: bigint): number {
        return Number(modPow(a, (p - 1n) / 2n, p));
    }

    public static tonelli(n: bigint, p: bigint): bigint {
        if (TonelliShanks.legendre(n, p) !== 1) {
            throw new Error("not a square (mod p)");
        }

        let q = p - 1n;
        let s = 0n;
        while (q % 2n === 0n) {
            q /= 2n;
            s++;
        }

        if (s === 1n) {
            return modPow(n, (p + 1n) / 4n, p);
        }

        let z = 2n;
        while (TonelliShanks.legendre(z, p) !== Number(p) - 1) {
            z++;
        }

        let c = BigInt(modPow(z, q, p));
        let r = BigInt(modPow(n, (q + 1n) / 2n, p));
        let t = BigInt(modPow(n, q, p));
        let m = s;

        while (t !== 1n) {
            let t2: bigint = t;
            let i = 1n;
            for (; i < m; i++) {
                t2 = (t2 * t2) % p;
                if (t2 === 1n) {
                    break;
                }
            }

            let b = BigInt(modPow(c, 2n ** (m - i - 1n), p));
            r = (r * b) % p;
            c = (b * b) % p;
            t = (t * c) % p;
            m = i;
        }

        return r;
    }

    public static main(): void {
        const ttest: [bigint, bigint][] = [
            [10n, 13n],
            [56n, 101n],
            [1030n, 10009n],
            [44402n, 100049n],
            [665820697n, 1000000009n],
            [881398088036n, 1000000000039n],
            [41660815127637347468140745042827704103445750172002n, 10n ** 50n + 577n]
        ];

        for (const [n, p] of ttest) {
            const r = TonelliShanks.tonelli(n, p);
            console.assert((r * r) % p === n % p);
            console.log(`n = ${n} p = ${p}`);
            console.log(`\t  roots : ${r} ${p - r}`);
        }
    }
}

TonelliShanks.main();

