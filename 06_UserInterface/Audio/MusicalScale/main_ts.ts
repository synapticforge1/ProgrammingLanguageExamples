// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D66): writes the scale to scale.wav in EXAMPLE_BUILD_DIR instead of playing it through the jsr:@mutefish/web-audio-api
// Changed (D92): Node's standard library replaces Deno's.
import { writeFileSync } from "node:fs";
import process from "node:process";

//   AudioContext (oscillator and timers), uses the equal-temperament frequencies from A4 = 440 Hz, and prints each note, the sample count and the WAV size.

const FS = 44100;

// One sine note of durationMs, with a 50 ms fade-out to keep it crisp, as 16-bit samples
function noteSamples(frequency: number, durationMs: number): Int16Array {
  const n = Math.floor(FS * durationMs / 1000);
  const fadeLen = Math.floor(FS * 0.05);
  const out = new Int16Array(n);
  for (let i = 0; i < n; i++) {
    let s = Math.sin(frequency * (i / FS) * 2 * Math.PI);
    if (i >= n - fadeLen) s *= 1.0 - (i - (n - fadeLen)) / (fadeLen - 1);
    out[i] = Math.trunc(s * 32767);
  }
  return out;
}

function main() {
  const names = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"];
  const semitones = [0, 2, 4, 5, 7, 9, 11, 12];
  const notes = semitones.map((s) => 440 * 2 ** ((s - 9) / 12));
  const parts: Int16Array[] = [];
  notes.forEach((f, k) => {
    console.log(`${names[k]} ${f.toFixed(2)}`);
    parts.push(noteSamples(f, 500));
  });
  const total = parts.reduce((a, p) => a + p.length, 0);
  const dataLen = total * 2;
  const wav = new Uint8Array(44 + dataLen);
  const v = new DataView(wav.buffer);
  const tag = (at: number, t: string) => { for (let i = 0; i < 4; i++) wav[at + i] = t.charCodeAt(i); };
  tag(0, "RIFF"); v.setUint32(4, 36 + dataLen, true);
  tag(8, "WAVE"); tag(12, "fmt "); v.setUint32(16, 16, true);
  v.setUint16(20, 1, true); v.setUint16(22, 1, true); // PCM, mono
  v.setUint32(24, FS, true); v.setUint32(28, FS * 2, true);
  v.setUint16(32, 2, true); v.setUint16(34, 16, true);
  tag(36, "data"); v.setUint32(40, dataLen, true);
  let pos = 44;
  for (const p of parts) for (const s of p) { v.setInt16(pos, s, true); pos += 2; }

  const dir = process.env.EXAMPLE_BUILD_DIR;
  if (dir) writeFileSync(`${dir}/scale.wav`, wav);
  console.log(`Samples: ${total}`);
  console.log(`WAV bytes: ${wav.length}`);
}

main();
