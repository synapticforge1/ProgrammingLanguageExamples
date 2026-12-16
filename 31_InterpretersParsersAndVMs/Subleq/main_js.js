// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (subleqCode.txt). See ATTRIBUTION.md.
// Changed from the RC code besides the data: the machine stops when the instruction pointer is negative (the RC loop never ended).
const fs = require('fs');

class Subleq {
    static main() {
        // subleqCode.txt: the number of words, then the words
        const mem = fs.readFileSync('subleqCode.txt', 'utf8').trim().split(/\s+/).slice(1).map(Number);
        const readline = require('readline').createInterface({
            input: process.stdin,
            output: process.stdout
        });

        let instructionPointer = 0;
        const loop = () => {
            if (instructionPointer < 0) {
                readline.close();
                return;
            }
            const a = mem[instructionPointer];
            const b = mem[instructionPointer + 1];

            if (a === -1) {
                readline.question('', (input) => {
                    mem[b] = parseInt(input, 10);
                    instructionPointer += 3;
                    loop();
                });
            } else if (b === -1) {
                process.stdout.write(String.fromCharCode(mem[a]));
                instructionPointer += 3;
                loop();
            } else {
                mem[b] -= mem[a];
                if (mem[b] < 1) {
                    instructionPointer = mem[instructionPointer + 2];
                } else {
                    instructionPointer += 3;
                }
                loop();
            }
        };
        loop();
    }
}

// Run the main function
Subleq.main();
