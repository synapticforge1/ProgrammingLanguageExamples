// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data: it keeps the code table, the makecode/maketime/maketone steps and the unit-based timing, but writes morse.wav (D32) instead of scheduling Web Audio tones. See ATTRIBUTION.md.
const fs = require("fs");

function morsecode(text) {
  const unit = 50;      // element time in ms
  const freq = 1280;    // tone frequency in Hz
  const rate = 44100;
  const samples = [];

  // morsecode (the characters of the shared table; "_" is the dash)
  const code = {
    "!": "___.", '"': "._.._.", "$": "..._.._", "'": ".____.", "(": "_.__.", ")": "_.__._", "+": "._._.",
    ",": "__..__", "-": "_...._", ".": "._._._", "/": "_.._.",
    0: "_____", 1: ".____", 2: "..___", 3: "...__", 4: "...._", 5: ".....", 6: "_....", 7: "__...", 8: "___..", 9: "____.",
    ":": "___...", ";": "_._._.", "=": "_..._", "?": "..__..", "@": ".__._.",
    a: "._", b: "_...", c: "_._.", d: "_..", e: ".", f: ".._.", g: "__.", h: "....", i: "..", j: ".___",
    k: "_._", l: "._..", m: "__", n: "_.", o: "___", p: ".__.", q: "__._", r: "._.", s: "...", t: "_",
    u: ".._", v: "..._", w: ".__", x: "_.._", y: "_.__", z: "__..",
    "[": "_.__.", "]": "_.__._", "_": "..__._",
  };
  let shown = "";

  // generate tone (or silence) for a duration; integer-only samples (a triangle wave)
  function maketone(on, ms) {
    const count = Math.floor(rate * ms / 1000);
    for (let i = 0; i < count; i++) {
      let s = 0;
      if (on) {
        const p = (i * freq) % rate;
        s = 2 * (p < 11025 ? p : p < 33075 ? 22050 - p : p - rate);
      }
      samples.push(s);
    }
  }

  // generate time for code
  function maketime(data) {
    for (const timedata of data) {
      maketone(true, timedata === "_" ? 3 * unit : unit);
      // tone gap
      maketone(false, unit);
    }
    // char gap
    maketone(false, 2 * unit);
  }

  // generate code for text
  function makecode(data) {
    for (const word of data.trim().split(" ")) {
      for (const c of word) {
        const codedata = code[c.toLowerCase()] ?? "?";
        shown += codedata.replaceAll("_", "-") + " ";
        maketime(codedata);
      }
      // word gap
      maketone(false, 4 * unit);
      shown += "   ";
    }
  }

  makecode(text);
  console.log(shown);
  return samples;
}

const message = "The red fox chased the black sheep.";
console.log("Message: " + message);
const samples = morsecode(message);

// RIFF/WAVE, PCM, 16-bit mono
const data = samples.length * 2;
const wav = Buffer.alloc(44 + data);
wav.write("RIFF", 0); wav.writeUInt32LE(36 + data, 4); wav.write("WAVEfmt ", 8);
wav.writeUInt32LE(16, 16); wav.writeUInt16LE(1, 20); wav.writeUInt16LE(1, 22);
wav.writeUInt32LE(44100, 24); wav.writeUInt32LE(88200, 28); wav.writeUInt16LE(2, 32); wav.writeUInt16LE(16, 34);
wav.write("data", 36); wav.writeUInt32LE(data, 40);
samples.forEach((s, i) => wav.writeInt16LE(s, 44 + 2 * i));
let sum = 0;
for (const b of wav) sum += b;
fs.writeFileSync("morse.wav", wav);
console.log(`Wrote morse.wav: ${wav.length} bytes, checksum ${sum}`);
