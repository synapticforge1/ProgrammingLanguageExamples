function nextfrom(w: Record<string, string[]>, name: string): string {
        while (true) {
            const nxt = w[name][0];
            w[name] = [...w[name].slice(1), w[name][0]];
            if ('0' <= nxt[0] && nxt[0] <= '9') {
                return nxt;
            }
            name = nxt;
        }
    }
    
    function main() {
        const groups = `
            A: 1 2 3
            A: 1 B 2; B: 3 4
            A: 1 D D; D: 6 7 8
            A: 1 B C; B: 3 4; C: 5 B`.trim().split('\n');
    
        for (const group of groups) {
            console.log(`Intersecting Number Wheel group:\n  ${group}`);
            const wheel: Record<string, string[]> = {};
            let first: string | null = null;
    
            for (const w of group.trim().split(';')) {
                const [name, ...values] = w.trim().split(' ');
                wheel[name.slice(0, -1)] = values;
                if (first === null) {
                    first = name.slice(0, -1);
                }
            }
    
            const gen = Array.from({ length: 20 }, () => nextfrom(wheel, first!)).join(' ');
            console.log(`  Generates:\n    ${gen} ...\n`);
        }
    }
    
    main();
    
    