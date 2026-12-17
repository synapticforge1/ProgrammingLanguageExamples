// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (the Rosetta Code JavaScript solution plays the notes through the browser AudioContext; D66 asks for a WAV file instead). Task text: GFDL 1.3. See ATTRIBUTION.md.
const fs = require("fs");

const FS = 44100;
const NOTE_SAMPLES = 22050; // 500 ms
const FADE_LEN = 2205; // 50 ms
const names = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"];
const semitones = [0, 2, 4, 5, 7, 9, 11, 12];

const dataLen = names.length * NOTE_SAMPLES * 2;
const wav = Buffer.alloc(44 + dataLen);
wav.write("RIFF", 0); wav.writeUInt32LE(36 + dataLen, 4);
wav.write("WAVEfmt ", 8); wav.writeUInt32LE(16, 16);
wav.writeUInt16LE(1, 20); wav.writeUInt16LE(1, 22); // PCM, mono
wav.writeUInt32LE(FS, 24); wav.writeUInt32LE(FS * 2, 28);
wav.writeUInt16LE(2, 32); wav.writeUInt16LE(16, 34);
wav.write("data", 36); wav.writeUInt32LE(dataLen, 40);
let pos = 44;
names.forEach((name, k) => {
    const freq = 440 * 2 ** ((semitones[k] - 9) / 12);
    console.log(`${name} ${freq.toFixed(2)}`);
    for (let i = 0; i < NOTE_SAMPLES; i++) {
        let s = Math.sin(freq * (i / FS) * 2 * Math.PI);
        if (i >= NOTE_SAMPLES - FADE_LEN) s *= 1.0 - (i - (NOTE_SAMPLES - FADE_LEN)) / (FADE_LEN - 1);
        wav.writeInt16LE(Math.trunc(s * 32767), pos);
        pos += 2;
    }
});
const dir = process.env.EXAMPLE_BUILD_DIR;
if (dir) fs.writeFileSync(`${dir}/scale.wav`, wav);
console.log(`Samples: ${names.length * NOTE_SAMPLES}`);
console.log(`WAV bytes: ${wav.length}`);
