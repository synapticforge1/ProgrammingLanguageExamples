// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sPerm0(n: number): string {
        const allChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".substring(0, n);
        const allPerms = generatePermutations(allChars);
        let sp = allPerms[0];
        const toFind = new Set(allPerms.slice(1));
    
        while (toFind.size > 0) {
            for (let skip = 1; skip < n; skip++) {
                const trialAdds = generatePermutations(sp.substring(sp.length - n, sp.length).substring(0, skip));
                let found = false;
                for (const trialAdd of trialAdds) {
                    const trialPerm = (sp + trialAdd).substring(sp.length + trialAdd.length - n);
                    if (toFind.has(trialPerm)) {
                        sp += trialAdd;
                        toFind.delete(trialPerm);
                        found = true;
                        break;
                    }
                }
                if (found) {
                    break;
                }
            }
        }
    
        const result = sp;
        if (!allPerms.every(perm => result.includes(perm))) {
            throw new Error("Not all permutations are included in the result");
        }
        return result;
}
    
function sPerm1(n: number): string {
        const allChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".substring(0, n);
        const allPerms = generatePermutations(allChars);
        allPerms.sort();
        const perms = [...allPerms];
        let sp = "";
    
        while (perms.length > 0) {
            const nxt = perms.pop()!;
            if (!sp.includes(nxt)) {
                sp += nxt;
            }
        }
    
        const result = sp;
        if (!allPerms.every(perm => result.includes(perm))) {
            throw new Error("Not all permutations are included in the result");
        }
        return result;
}
    
function sPerm2(n: number): string {
        const allChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".substring(0, n);
        const allPerms = generatePermutations(allChars);
        allPerms.sort();
        const perms = [...allPerms];
        let sp = "";
    
        while (perms.length > 0) {
            let nxt = perms.shift()!;
            if (!sp.includes(nxt)) {
                sp += nxt;
            }
            if (perms.length > 0) {
                nxt = perms.pop()!;
                if (!sp.includes(nxt)) {
                    sp += nxt;
                }
            }
        }
    
        const result = sp;
        if (!allPerms.every(perm => result.includes(perm))) {
            throw new Error("Not all permutations are included in the result");
        }
        return result;
}
    
function sPerm3(n: number, cmp: (s1: string, s2: string) => number): string {
        const allChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".substring(0, n);
        const allPerms = generatePermutations(allChars);
        allPerms.sort();
        const perms = [...allPerms];
        let sp = "";
    
        while (perms.length > 0) {
            const lastN = sp.length < n ? sp : sp.substring(sp.length - n);
            const nxt = perms.reduce((max, current) => {
                return cmp(current, lastN) > cmp(max, lastN) ? current : max;
            }, perms[0]);
            perms.splice(perms.indexOf(nxt), 1);
            if (!sp.includes(nxt)) {
                sp += nxt;
            }
        }
    
        const result = sp;
        if (!allPerms.every(perm => result.includes(perm))) {
            throw new Error("Not all permutations are included in the result");
        }
        return result;
}
    
function sPerm3Max(n: number): string {
        return sPerm3(n, (pm, lastN) => countMatchingChars(pm, lastN));
}
    
function sPerm3Min(n: number): string {
        return sPerm3(n, (pm, lastN) => -countMatchingChars(pm, lastN));
}
    
function generatePermutations(str: string): string[] {
        const permutations: string[] = [];
        generatePermutationsHelper("", str, permutations);
        return permutations;
}
    
function generatePermutationsHelper(prefix: string, str: string, permutations: string[]): void {
        const n = str.length;
        if (n === 0) {
            permutations.push(prefix);
        } else {
            for (let i = 0; i < n; i++) {
                generatePermutationsHelper(prefix + str.charAt(i), str.substring(0, i) + str.substring(i + 1, n), permutations);
            }
        }
}
    
function countMatchingChars(s1: string, s2: string): number {
        let count = 0;
        for (let i = 0; i < Math.min(s1.length, s2.length); i++) {
            if (s1.charAt(i) === s2.charAt(i)) {
                count++;
            }
        }
        return count;
}
    
function factorial(n: number): number {
        if (n === 0 || n === 1) return 1;
        return n * factorial(n - 1);
}
    
interface SuperpermutationAlgorithm {
        name: string;
        doc: string;
        function: (n: number) => string;
}

(function main(){
    const MAXN = 7;
    const longest: number[] = Array.from({ length: MAXN + 1 }, (_, i) => factorial(i) * i);
    const weight: Record<string, number> = {};
    const runtime: Record<string, number> = {};
    
    console.log("Generate a short Superpermutation of n characters A... as a string using various algorithms.");
    
    const algorithms: SuperpermutationAlgorithm[] = [
        { name: "s_perm0", doc: "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", function: sPerm0 },
        { name: "s_perm1", doc: "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", function: sPerm1 },
        { name: "s_perm2", doc: "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", function: sPerm2 },
        { name: "s_perm3_max", doc: "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", function: sPerm3Max },
        { name: "s_perm3_min", doc: "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", function: sPerm3Min }
    ];
    
    for (const algo of algorithms) {
        console.log(`\n###\n### ${algo.name}\n###`);
        console.log(`\n${algo.doc}\n`);
        weight[algo.name] = 1.0;
        runtime[algo.name] = 0;
    
        for (let n = 1; n <= MAXN; n++) {
            const start = performance.now();
            const sp = algo.function(n);
            const t = performance.now() - start;
            runtime[algo.name] += t;
    
            const lenSp = sp.length;
            const wt = Math.pow(lenSp / longest[n], 2);
            console.log(`  For N=${n}: SP length ${String(lenSp).padStart(5)} Max: ${String(longest[n]).padStart(5)} Weight: ${wt.toFixed(2).padStart(5)}`);
            weight[algo.name] *= wt;
        }
    
        weight[algo.name] = Math.pow(weight[algo.name], 1.0 / MAXN);
        weight[algo.name] = 1 / weight[algo.name];
        console.log(`${" ".repeat(29)} Overall Weight: ${weight[algo.name].toFixed(2).padStart(5)}`);
        // Timings differ on every run: they go to stderr (D18), not into the compared output.
        console.error(`  ${algo.name}: ${(runtime[algo.name] / 1000).toFixed(1)} seconds`);
    }
    
    console.log("\n###\n### Algorithms ordered by shortest superpermutations first\n###");
    Object.entries(weight)
        .sort(([, a], [, b]) => b - a)
        .forEach(([key, value]) => console.log(`${key.padStart(12)} (${value.toFixed(3)})`));
    
    console.error("\n###\n### Algorithms ordered by shortest runtime first\n###");
    Object.entries(runtime)
        .sort(([, a], [, b]) => a - b)
        .forEach(([key, value]) => console.error(`${key.padStart(12)} (${(value / 1000).toFixed(3)})`));
})()