function powersetlist(s: number[]): number[][] {
        let r: number[][] = [[]];
        for (const e of s) {
            console.log(`r: ${JSON.stringify(r).padEnd(55)} e: ${e}`);
            r = r.concat(r.map(x => [...x, e]));
        }
        return r;
    }
    
    const s: number[] = [0, 1, 2, 3];
    console.log(`\npowersetlist(${JSON.stringify(s)}) =\n  ${JSON.stringify(powersetlist(s))}`);
    
    