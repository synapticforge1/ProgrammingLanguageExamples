// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D59): reads rsc/input.txt when no file is given.
import * as fs from 'fs';
import * as readline from 'readline';

const infile = process.argv.length > 2 ? process.argv[2] : "rsc/input.txt";
const outfile = process.argv.length > 3 ? process.argv[3] : process.stdout.fd;

function includefile(s: string): string {
    try {
        const regex = /(\s)include\("([^"]+)"\)(\s)/;
        const match = s.match(regex);
        if (match) {
            const [, before, filename, after] = match;
            return before + fs.readFileSync(filename, 'utf-8') + after;
        }
        return s;
    } catch (error) {
        console.warn(error);
        return s;
    }
}

function processInput(input: string): string {
    return input.replace(/\s*include\("([^"]+)"\)\s*/g, includefile);
}

if (infile === process.stdin.fd) {
    const rl = readline.createInterface({
        input: process.stdin,
        output: process.stdout,
        terminal: false
    });

    let input = '';
    rl.on('line', (line) => {
        input += line + '\n';
    });

    rl.on('close', () => {
        const output = processInput(input);
        if (outfile === process.stdout.fd) {
            console.log(output);
        } else {
            fs.writeFileSync(outfile, output);
        }
    });
} else {
    const input = fs.readFileSync(infile, 'utf-8');
    const output = processInput(input);
    if (outfile === process.stdout.fd) {
        console.log(output);
    } else {
        fs.writeFileSync(outfile, output);
    }
}

