// Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D18): the keyword, the Q option and the plain text are fixed (the task's example) instead of read from the terminal.
// Changed (D92): fields are declared in the class body and a constant object replaces the enum, because Node only strips types.
const PlayfairOption = {
    NO_Q: 0,
    I_EQUALS_J: 1,
} as const;
type PlayfairOption = (typeof PlayfairOption)[keyof typeof PlayfairOption];
    
    class Playfair {
        private table: string[][] = Array(5).fill(null).map(() => Array(5).fill(''));
    
        private keyword: string;
        private pfo: PlayfairOption;

        constructor(keyword: string, pfo: PlayfairOption) {
            this.keyword = keyword;
            this.pfo = pfo;
            this.initTable();
        }
    
        private initTable(): void {
            const used: boolean[] = new Array(26).fill(false);
            if (this.pfo === PlayfairOption.NO_Q) {
                used[16] = true; // Q used
            } else {
                used[9] = true; // J used
            }
            const alphabet = this.keyword.toUpperCase() + "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
            let i = 0;
            let j = 0;
            for (let k = 0; k < alphabet.length; k++) {
                const c = alphabet[k];
                if (c < 'A' || c > 'Z') continue;
                const d = c.charCodeAt(0) - 65;
                if (!used[d]) {
                    this.table[i][j] = c;
                    used[d] = true;
                    if (++j === 5) {
                        if (++i === 5) break; // table has been filled
                        j = 0;
                    }
                }
            }
        }
    
        private getCleanText(plainText: string): string {
            const plainText2 = plainText.toUpperCase();
            let cleanText = "";
            let prevChar = '\u0000';
            for (let i = 0; i < plainText2.length; i++) {
                let nextChar = plainText2[i];
                if (nextChar < 'A' || nextChar > 'Z' || (nextChar === 'Q' && this.pfo === PlayfairOption.NO_Q)) continue;
                if (nextChar === 'J' && this.pfo === PlayfairOption.I_EQUALS_J) nextChar = 'I';
                if (nextChar !== prevChar) {
                    cleanText += nextChar;
                } else {
                    cleanText += "X" + nextChar;
                }
                prevChar = nextChar;
            }
            const len = cleanText.length;
            if (len % 2 === 1) {
                cleanText += (cleanText[len - 1] !== 'X') ? 'X' : 'Z';
            }
            return cleanText;
        }
    
        private findChar(c: string): [number, number] {
            for (let i = 0; i < 5; i++) {
                for (let j = 0; j < 5; j++) {
                    if (this.table[i][j] === c) return [i, j];
                }
            }
            return [-1, -1];
        }
    
        encode(plainText: string): string {
            const cleanText = this.getCleanText(plainText);
            let cipherText = "";
            const length = cleanText.length;
            for (let i = 0; i < length; i += 2) {
                const [row1, col1] = this.findChar(cleanText[i]);
                const [row2, col2] = this.findChar(cleanText[i + 1]);
                if (row1 === row2) {
                    cipherText += this.table[row1][(col1 + 1) % 5] + this.table[row2][(col2 + 1) % 5];
                } else if (col1 === col2) {
                    cipherText += this.table[(row1 + 1) % 5][col1] + this.table[(row2 + 1) % 5][col2];
                } else {
                    cipherText += this.table[row1][col2] + this.table[row2][col1];
                }
                if (i < length - 2) cipherText += " ";
            }
            return cipherText;
        }
    
        decode(cipherText: string): string {
            let decodedText = "";
            const length = cipherText.length;
            for (let i = 0; i < length; i += 3) {
                const [row1, col1] = this.findChar(cipherText[i]);
                const [row2, col2] = this.findChar(cipherText[i + 1]);
                if (row1 === row2) {
                    decodedText += this.table[row1][(col1 + 4) % 5] + this.table[row2][(col2 + 4) % 5];
                } else if (col1 === col2) {
                    decodedText += this.table[(row1 + 4) % 5][col1] + this.table[(row2 + 4) % 5][col2];
                } else {
                    decodedText += this.table[row1][col2] + this.table[row2][col1];
                }
                if (i < length - 3) decodedText += " ";
            }
            return decodedText;
        }
    
        printTable(): void {
            console.log("The table to be used is :\n");
            for (let i = 0; i < 5; i++) {
                console.log(this.table[i].join(" "));
            }
        }
    }
    
    function main() {
        const keyword = "Playfair example";
        const pfo = PlayfairOption.I_EQUALS_J; // J = I
        const playfair = new Playfair(keyword, pfo);
        playfair.printTable();
    
        const plainText = "Hide the gold in...the TREESTUMP!!!";
        const encodedText = playfair.encode(plainText);
        console.log(`\nEncoded text is : ${encodedText}`);
        const decodedText = playfair.decode(encodedText);
        console.log(`Decoded text is : ${decodedText}`);
    }
    
    main();
    
    