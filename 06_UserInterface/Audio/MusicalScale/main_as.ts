// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// WASI: wasmtime preopens only the example folder, so EXAMPLE_BUILD_DIR is out of reach. The program builds the same
// WAV bytes in memory, prints the same summary and writes no scale.wav file (D66).
const FS: i32 = 44100;
const NOTE_SAMPLES: i32 = 22050; // 500 ms
const FADE_LEN: i32 = 2205; // 50 ms

function twoDecimals(x: f64): string {
  const c: i64 = <i64>Math.round(x * 100.0);
  const frac: i64 = c % 100;
  return (c / 100).toString() + "." + (frac < 10 ? "0" : "") + frac.toString();
}

function put16(b: Uint8Array, at: i32, v: u32): void {
  b[at] = <u8>(v & 255);
  b[at + 1] = <u8>((v >> 8) & 255);
}

function put32(b: Uint8Array, at: i32, v: u32): void {
  put16(b, at, v & 65535);
  put16(b, at + 2, (v >> 16) & 65535);
}

function putTag(b: Uint8Array, at: i32, t: string): void {
  for (let i = 0; i < 4; i++) b[at + i] = <u8>t.charCodeAt(i);
}

const names: string[] = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"];
const semitones: i32[] = [0, 2, 4, 5, 7, 9, 11, 12];
const total: i32 = 8 * NOTE_SAMPLES;
const dataLen: u32 = <u32>(total * 2);
const wav = new Uint8Array(44 + <i32>dataLen);

putTag(wav, 0, "RIFF"); put32(wav, 4, 36 + dataLen);
putTag(wav, 8, "WAVE"); putTag(wav, 12, "fmt "); put32(wav, 16, 16);
put16(wav, 20, 1); put16(wav, 22, 1); // PCM, mono
put32(wav, 24, <u32>FS); put32(wav, 28, <u32>(FS * 2));
put16(wav, 32, 2); put16(wav, 34, 16);
putTag(wav, 36, "data"); put32(wav, 40, dataLen);

for (let k = 0; k < 8; k++) {
  const freq: f64 = 440.0 * Math.pow(2.0, <f64>(semitones[k] - 9) / 12.0);
  console.log(names[k] + " " + twoDecimals(freq));
  for (let i = 0; i < NOTE_SAMPLES; i++) {
    let s: f64 = Math.sin(freq * (<f64>i / <f64>FS) * 2.0 * Math.PI);
    if (i >= NOTE_SAMPLES - FADE_LEN) s *= 1.0 - <f64>(i - (NOTE_SAMPLES - FADE_LEN)) / <f64>(FADE_LEN - 1);
    const v: i16 = <i16>(s * 32767.0);
    put16(wav, 44 + (k * NOTE_SAMPLES + i) * 2, <u32>(<u16>v));
  }
}
console.log("Samples: " + total.toString());
console.log("WAV bytes: " + wav.length.toString());
