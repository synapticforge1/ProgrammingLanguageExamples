#! bun run --bun
function main(): void {
    
        let lalpha: string = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
        let ralpha: string = "PTLNBQDEOYSFAVZKGJRIHWXUMC";
        let msg: string = "WELLDONEISBETTERTHANWELLSAID";
        console.log("L:", lalpha);
        console.log("R:", ralpha);
        console.log("I:", msg);
        console.log("O:", doChao(msg, lalpha, ralpha, 1, 0), "\n");
        doChao(msg, lalpha, ralpha, 1, 1);
    }
    
    function doChao(msg: string, lalpha: string, ralpha: string, en: number = 1, show: number = 0): string {
        msg = correctCase(msg);
        let out: string = "";    
        if (show) {
            console.log("=".repeat(54));        
            console.log(10 * " " + "left:" + 21 * " " + "right: ");
            console.log("=".repeat(54));        
            console.log(lalpha, ralpha, "\n");
        }
        for (let L of msg) {
            if (en) {
                [lalpha, ralpha] = rotateWheels(lalpha, ralpha, L);
                out += lalpha[0];
            } else {
                [ralpha, lalpha] = rotateWheels(ralpha, lalpha, L);
                out += ralpha[0];
            }
            [lalpha, ralpha] = scrambleWheels(lalpha, ralpha);
            if (show) {
                console.log(lalpha, ralpha);            
            }
        }
        return out;
    }
    
    function makeAlpha(key: string = ""): string {
        const alpha: string = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
        let z: Set<string> = new Set();
        key = Array.from(key + alpha.split('').reverse().join(''))
                    .filter(x => !z.has(x.toUpperCase()) && z.add(x.toUpperCase()))
                    .join('');
        return key;
    }
    
    function correctCase(string: string): string {
        return Array.from(string).filter(s => s.match(/[A-Za-z]/)).join('').toUpperCase();
    }
    
    function permu(alp: string, num: number): string {
        let part1: string = alp.slice(0, num);
        let part2: string = alp.slice(num);
        return part1.split('').reverse().join('') + part2;
    }
    
    function rotateWheels(lalph: string, ralph: string, key: string): [string, string] {
        let newin: number = ralph.indexOf(key);
        return [permu(lalph, newin), permu(ralph, newin)];    
    }
    
    function scrambleWheels(lalph: string, ralph: string): [string, string] {
        lalph = [lalph[0], ...lalph.slice(2, 14), lalph[1], ...lalph.slice(14)].join('');
        ralph = [...ralph.slice(1, 3), ...ralph.slice(4, 15), ralph[3], ...ralph.slice(15), ralph[0]].join('');
        return [lalph, ralph];
    }
    
    main();    