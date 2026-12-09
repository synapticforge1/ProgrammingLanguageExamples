const CHARS_PER_LINE = 48;
const CHUNK_SIZE = 6;
const COLS = 8;
const DEMO = true;  // would normally be set to false

enum FileType { OTP, ENC, DEC }

String.prototype.isAlpha = function() {
    return /^[A-Z]+$/.test(this);
}

String.prototype.toAlpha = function() {
    return this.split('').filter(c => c.isAlpha()).join('');
}

String.prototype.isOtpRelated = function() {
    return this.endsWith(".1tp") || this.endsWith(".1tp_cpy") ||
           this.endsWith(".1tp_enc") || this.endsWith(".1tp_dec");
}

async function makePad(nLines: number): Promise<string> {
    const nChars = nLines * CHARS_PER_LINE;
    const sr = new Uint8Array(nChars);
    crypto.getRandomValues(sr);
    const sb = Array.from(sr).map(c => String.fromCharCode((c % 26) + 65)).join('');
    return inChunks(sb, nLines, FileType.OTP);
}

async function vigenere(text: string, key: string, encrypt: boolean = true): Promise<string> {
    const sb = [];
    for (let i = 0; i < text.length; i++) {
        const c = text.charCodeAt(i);
        const k = key.charCodeAt(i);
        const ci = encrypt ? (c + k - 130) % 26 : (c - k + 26) % 26;
        sb.push(String.fromCharCode(ci + 65));
    }
    const temp = sb.length % CHARS_PER_LINE;
    if (temp > 0) {  // pad with random characters so each line is a full one
        const sr = new Uint8Array(CHARS_PER_LINE - temp);
        crypto.getRandomValues(sr);
        sb.push(...Array.from(sr).map(c => String.fromCharCode((c % 26) + 65)));
    }
    const ft = encrypt ? FileType.ENC : FileType.DEC;
    return inChunks(sb.join(''), Math.ceil(sb.length / CHARS_PER_LINE), ft);
}

async function inChunks(text: string, nLines: number, ft: FileType): Promise<string> {
    const chunks = text.match(new RegExp(`.{1,${CHUNK_SIZE}}`, 'g')) || [];
    const sb = [];
    for (let i = 0; i < nLines; i++) {
        const j = i * COLS;
        sb.push(" " + chunks.slice(j, j + COLS).join(" ") + "\n");
    }
    const s = " file\n" + sb.join('');
    switch (ft) {
        case FileType.OTP: return "# OTP" + s;
        case FileType.ENC: return "# Encrypted" + s;
        case FileType.DEC: return "# Decrypted" + s;
    }
}

async function menu(): Promise<number> {
    console.log(`
        |
        |1. Create one time pad file.
        |
        |2. Delete one time pad file.
        |
        |3. List one time pad files.
        |
        |4. Encrypt plain text.
        |
        |5. Decrypt cipher text.
        |
        |6. Quit program.
        |
    `);
    let choice: number | null;
    do {
        const input = prompt("Your choice (1 to 6) : ");
        choice = input ? parseInt(input) : null;
    } while (choice === null || choice < 1 || choice > 6);
    return choice;
}

async function main() {
    while (true) {
        const choice = await menu();
        console.log();
        switch (choice) {
            case 1: {  // Create OTP
                console.log("Note that encrypted lines always contain 48 characters.\n");
                const fileName = (prompt("OTP file name to create (without extension) : ") || "") + ".1tp";
                let nLines: number | null;

                do {
                    const input = prompt("Number of lines in OTP (max 1000) : ");
                    nLines = input ? parseInt(input) : null;
                } while (nLines === null || nLines < 1 || nLines > 1000);

                const key = await makePad(nLines);
                await Deno.writeTextFile(fileName, key);
                console.log(`\n'${fileName}' has been created in the current directory.`);
                if (DEMO) {
                    const fileName2 = fileName + "_cpy";  // copy for decryption
                    await Deno.writeTextFile(fileName2, key);
                    console.log(`'${fileName2}' has been created in the current directory.`);
                    console.log("\nThe contents of these files are :\n");
                    console.log(key);
                }
                break;
            }

            case 2: {  // Delete OTP
                console.log("Note that this will also delete ALL associated files.\n");
                const toDelete1 = (prompt("OTP file name to delete (without extension) : ") || "") + ".1tp";
                const toDelete2 = toDelete1 + "_cpy";
                const toDelete3 = toDelete1 + "_enc";
                const toDelete4 = toDelete1 + "_dec";
                const allToDelete = [toDelete1, toDelete2, toDelete3, toDelete4];
                let deleted = 0;
                console.log();
                for (const name of allToDelete) {
                    if (await Deno.stat(name).catch(() => false)) {
                        await Deno.remove(name);
                        deleted++;
                        console.log(`'${name}' has been deleted from the current directory.`);
                    }
                }
                if (deleted === 0) console.log("There are no files to delete.");
                break;
            }

            case 3: {  // List OTPs
                console.log("The OTP (and related) files in the current directory are:\n");
                const otpFiles = [];
                for await (const dirEntry of Deno.readDir(".")) {
                    if (dirEntry.isFile && dirEntry.name.isOtpRelated()) {
                        otpFiles.push(dirEntry.name);
                    }
                }
                otpFiles.sort();
                console.log(otpFiles.join("\n"));
                break;
            }

            case 4: {  // Encrypt
                const keyFile = (prompt("OTP file name to use (without extension) : ") || "") + ".1tp";
                if (await Deno.stat(keyFile).catch(() => false)) {
                    const lines = (await Deno.readTextFile(keyFile)).split('\n');
                    let first = lines.length;
                    for (let i = 0; i < lines.length; i++) {
                        if (lines[i].startsWith(" ")) {
                            first = i;
                            break;
                        }
                    }
                    if (first === lines.length) {
                        console.log("\nThat file has no unused lines.");
                        continue;
                    }
                    const lines2 = lines.slice(first);  // get rid of comments and used lines

                    console.log("Text to encrypt :-\n");
                    const text = (prompt() || "").toUpperCase().toAlpha();
                    const len = text.length;
                    let nLines = Math.ceil(len / CHARS_PER_LINE);

                    if (lines2.length >= nLines) {
                        const key = lines2.slice(0, nLines).join('').toAlpha();
                        const encrypted = await vigenere(text, key);
                        const encFile = keyFile + "_enc";
                        await Deno.writeTextFile(encFile, encrypted);
                        console.log(`\n'${encFile}' has been created in the current directory.`);
                        for (let i = first; i < first + nLines; i++) {
                            lines[i] = "-" + lines[i].slice(1);
                        }
                        await Deno.writeTextFile(keyFile, lines.join("\n"));
                        if (DEMO) {
                            console.log("\nThe contents of the encrypted file are :\n");
                            console.log(encrypted);
                        }
                    } else {
                        console.log("Not enough lines left in that file to do encryption");
                    }
                } else {
                    console.log("\nThat file does not exist.");
                }
                break;
            }

            case 5: {  // Decrypt
                const keyFile = (prompt("OTP file name to use (without extension) : ") || "") + ".1tp_cpy";
                if (await Deno.stat(keyFile).catch(() => false)) {
                    const keyLines = (await Deno.readTextFile(keyFile)).split('\n');
                    let first = keyLines.length;
                    for (let i = 0; i < keyLines.length; i++) {
                        if (keyLines[i].startsWith(" ")) {
                            first = i;
                            break;
                        }
                    }
                    if (first === keyLines.length) {
                        console.log("\nThat file has no unused lines.");
                        continue;
                    }
                    const keyLines2 = keyLines.slice(first);  // get rid of comments and used lines

                    const encFile = keyFile.slice(0, -8) + "enc";
                    if (await Deno.stat(encFile).catch(() => false)) {
                        const encLines = (await Deno.readTextFile(encFile)).split('\n').slice(1);  // exclude comment line
                        const nLines = encLines.length;
                        if (keyLines2.length >= nLines) {
                            const encrypted = encLines.join('').toAlpha();
                            const key = keyLines2.slice(0, nLines).join('').toAlpha();
                            const decrypted = await vigenere(encrypted, key, false);
                            const decFile = keyFile.slice(0, -8) + "dec";
                            await Deno.writeTextFile(decFile, decrypted);
                            console.log(`\n'${decFile}' has been created in the current directory.`);
                            for (let i = first; i < first + nLines; i++) {
                                keyLines[i] = "-" + keyLines[i].slice(1);
                            }
                            await Deno.writeTextFile(keyFile, keyLines.join("\n"));
                            if (DEMO) {
                                console.log("\nThe contents of the decrypted file are :\n");
                                console.log(decrypted);
                            }
                        } else {
                            console.log("Not enough lines left in that file to do decryption");
                        }
                    } else {
                        console.log(`\n'${encFile}' is missing.`);
                    }
                } else {
                    console.log("\nThat file does not exist.");
                }
                break;
            }

            default: return;  // Quit
        }
    }
}

main();

