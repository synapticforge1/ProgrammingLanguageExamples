// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D32): prints the codes, writes morse.wav (integer samples) and prints a checksum instead of playing it with PowerShell.
// Changed (D92): Node's standard library replaces Deno's.
import { writeFile } from "node:fs/promises";

const E_MS = 50;
const FREQ = 1280;
const SAMPLE_RATE = 44100;

const char2morse: Record<string, string> = {
    "A": ".-", "B": "-...", "C": "-.-.", "D": "-..", "E": ".",
    "F": "..-.", "G": "--.", "H": "....", "I": "..", "J": ".---",
    "K": "-.-", "L": ".-..", "M": "--", "N": "-.", "O": "---",
    "P": ".--.", "Q": "--.-", "R": ".-.", "S": "...", "T": "-",
    "U": "..-", "V": "...-", "W": ".--", "X": "-..-", "Y": "-.--",
    "Z": "--..", "0": "-----", "1": ".----", "2": "..---", "3": "...--",
    "4": "....-", "5": ".....", "6": "-....", "7": "--...", "8": "---..",
    "9": "----.", ".": ".-.-.-", ",": "--..--", "?": "..--..", " ": " "
};

function generateSegment(freq: number, durationMs: number): Int16Array {
    const numSamples = Math.floor(SAMPLE_RATE * durationMs / 1000);
    const samples = new Int16Array(numSamples);
    if (freq !== 0) {
        for (let i = 0; i < numSamples; i++) {
            // integer-only triangle wave, so every language writes the same bytes
            const p = i * freq % SAMPLE_RATE;
            samples[i] = 2 * (p < 11025 ? p : p < 33075 ? 22050 - p : p - SAMPLE_RATE);
        }
    }
    return samples;
}

// Helper to encode Int16Array to 16-bit PCM WAV
function encodeWav(samples: Int16Array): Uint8Array {
    const buffer = new ArrayBuffer(44 + samples.length * 2);
    const view = new DataView(buffer);
    const writeString = (off: number, s: string) => {
        for (let i = 0; i < s.length; i++) view.setUint8(off + i, s.charCodeAt(i));
    };
    writeString(0, "RIFF");
    view.setUint32(4, 36 + samples.length * 2, true);
    writeString(8, "WAVE");
    writeString(12, "fmt ");
    view.setUint32(16, 16, true);
    view.setUint16(20, 1, true);
    view.setUint16(22, 1, true);
    view.setUint32(24, SAMPLE_RATE, true);
    view.setUint32(28, SAMPLE_RATE * 2, true);
    view.setUint16(32, 2, true);
    view.setUint16(34, 16, true);
    writeString(36, "data");
    view.setUint32(40, samples.length * 2, true);
    for (let i = 0; i < samples.length; i++) {
        view.setInt16(44 + i * 2, samples[i], true);
    }
    return new Uint8Array(buffer);
}

let fullAudio = new Int16Array(0);
function appendAudio(newSegment: Int16Array) {
    const combined = new Int16Array(fullAudio.length + newSegment.length);
    combined.set(fullAudio);
    combined.set(newSegment, fullAudio.length);
    fullAudio = combined;
}

const message = "The red fox chased the black sheep.";
console.log(`Message: ${message}`);
let codes = "";

for (const word of message.toUpperCase().split(" ")) {
    for (const char of word) {
        const code = char2morse[char] || "";
        codes += code + " ";
        for (const symbol of code) {
            appendAudio(generateSegment(FREQ, symbol === "-" ? E_MS * 3 : E_MS));
            appendAudio(generateSegment(0, E_MS)); 
        }
        appendAudio(generateSegment(0, E_MS * 2)); 
    }
    appendAudio(generateSegment(0, E_MS * 4)); 
    codes += "   ";
}
console.log(codes);

const wavData = encodeWav(fullAudio);
await writeFile("morse.wav", wavData);
const sum = wavData.reduce((acc, b) => acc + b, 0);
console.log(`Wrote morse.wav: ${wavData.length} bytes, checksum ${sum}`);
