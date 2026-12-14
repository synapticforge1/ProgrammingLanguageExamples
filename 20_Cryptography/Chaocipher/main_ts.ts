// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): permu no longer reverses the prefix (RC moves the prefix to the end unchanged); added the decryption round trip (D line).

function doChao(msg: string, lalpha: string, ralpha: string, en: number = 1, show: number = 0): string {
    msg = correctCase(msg);
    let out = "";
    let lalphaVar = lalpha;
    let ralphaVar = ralpha;
    if (show === 1) {
        console.log("=".repeat(54));
        console.log(`          left:${" ".repeat(21)}right: `);
        console.log("=".repeat(54));
        console.log(`${lalphaVar} ${ralphaVar}\n`);
    }
    for (const L of msg) {
        if (en === 1) {
            const [newLalpha, newRalpha] = rotateWheels(lalphaVar, ralphaVar, L);
            lalphaVar = newLalpha;
            ralphaVar = newRalpha;
            out += lalphaVar[0];
        } else {
            const [newRalpha, newLalpha] = rotateWheels(ralphaVar, lalphaVar, L);
            ralphaVar = newRalpha;
            lalphaVar = newLalpha;
            out += ralphaVar[0];
        }
        const [scrambledLalpha, scrambledRalpha] = scrambleWheels(lalphaVar, ralphaVar);
        lalphaVar = scrambledLalpha;
        ralphaVar = scrambledRalpha;
        if (show === 1) {
            console.log(`${lalphaVar} ${ralphaVar}`);
        }
    }
    return out;
}

function correctCase(str: string): string {
    return str.replace(/[^A-Za-z]/g, '').toUpperCase();
}

function rotateWheels(lalph: string, ralph: string, key: string): [string, string] {
    const newin = ralph.indexOf(key);
    return [permu(lalph, newin), permu(ralph, newin)];
}

function permu(alp: string, num: number): string {
    return alp.slice(num) + alp.slice(0, num);
}

function scrambleWheels(lalph: string, ralph: string): [string, string] {
    const lalphVar = lalph[0] + lalph.slice(2, 14) + lalph[1] + lalph.slice(14);
    const ralphVar = ralph.slice(1, 3) + ralph.slice(4, 15) + ralph[3] + ralph.slice(15) + ralph[0];
    return [lalphVar, ralphVar];
}

(function main(): void {
    const lalpha = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
    const ralpha = "PTLNBQDEOYSFAVZKGJRIHWXUMC";
    const msg = "WELLDONEISBETTERTHANWELLSAID";
    console.log(`L: ${lalpha}`);
    console.log(`R: ${ralpha}`);
    console.log(`I: ${msg}`);
    const cipher = doChao(msg, lalpha, ralpha, 1, 0);
    console.log(`O: ${cipher}\n`);
    doChao(msg, lalpha, ralpha, 1, 1);
    console.log();
    console.log(`D: ${doChao(cipher, lalpha, ralpha, 0, 0)}`);
})()