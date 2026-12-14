// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution); morse.wav is written with WASI calls, as AssemblyScript has no file API. Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, fd_write, fd_close } from "bindings/wasi_snapshot_preview1";

// Write bytes to a file in the preopened directory (fd 3), creating or truncating it.
function writeBytesFile(path: string, data: Uint8Array, length: i32): bool {
  const p = String.UTF8.encode(path);
  const out = memory.data(4);
  // oflags CREAT (1) | TRUNC (8); rights: all 30 WASI rights bits
  let err = path_open(3, 0, changetype<usize>(p), p.byteLength, 9, 0x3FFFFFFF, 0x3FFFFFFF, 0, out);
  if (err != 0) return false;
  const fd = load<u32>(out);
  // one iovec: pointer and length
  const iov = memory.data(8);
  store<usize>(iov, data.dataStart);
  store<usize>(iov, length, sizeof<usize>());
  err = fd_write(fd, iov, 1, out);
  fd_close(fd);
  return err == 0 && load<u32>(out) == <u32>length;
}

const E_MS: i32 = 50;     // element time in ms
const FREQ: i32 = 1280;   // tone frequency in Hz
const RATE: i32 = 44100;

const ASCII: string = "!\"$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_";
const ITU: string[] = [
  "---.", ".-..-.", "...-..-", ".----.", "-.--.", "-.--.-", ".-.-.", "--..--", "-....-", ".-.-.-", "-..-.",
  "-----", ".----", "..---", "...--", "....-", ".....", "-....", "--...", "---..", "----.",
  "---...", "-.-.-.", "-...-", "..--..", ".--.-.",
  ".-", "-...", "-.-.", "-..", ".", "..-.", "--.", "....", "..", ".---", "-.-", ".-..", "--",
  "-.", "---", ".--.", "--.-", ".-.", "...", "-", "..-", "...-", ".--", "-..-", "-.--", "--..",
  "-.--.", "-.--.-", "..--.-",
];

const audio = new Int16Array(700000);
let nAudio: i32 = 0;
const wav = new Uint8Array(44 + 1400000);
let pos: i32 = 0;

// Integer-only samples (a triangle wave) so every language writes the same bytes.
function generateSegment(frequency: i32, durationMs: i32): void {
  const count = RATE * durationMs / 1000;
  for (let i = 0; i < count; i++) {
    let s: i32 = 0;
    if (frequency != 0) {
      const p = i * frequency % RATE;
      s = 2 * (p < 11025 ? p : p < 33075 ? 22050 - p : p - RATE);
    }
    audio[nAudio++] = <i16>s;
  }
}

function put(v: u32, bytes: i32): void {
  for (let i = 0; i < bytes; i++) {
    wav[pos++] = <u8>((v >> (8 * i)) & 255);
  }
}

function putStr(s: string): void {
  for (let i = 0; i < s.length; i++) wav[pos++] = <u8>s.charCodeAt(i);
}

const message = "The red fox chased the black sheep.";
console.log("Message: " + message);
let shown = "";
for (let i = 0; i <= message.length; i++) {
  let c: i32 = i < message.length ? message.charCodeAt(i) : 32;
  if (c >= 97 && c <= 122) c -= 32;
  if (c == 32) {
    generateSegment(0, 4 * E_MS);          // gap between words (7E in all)
    shown += "   ";
    continue;
  }
  const x = ASCII.indexOf(String.fromCharCode(c));
  const code = x < 0 ? "?" : ITU[x];
  shown += code + " ";
  for (let k = 0; k < code.length; k++) {
    generateSegment(FREQ, code.charCodeAt(k) == 45 ? 3 * E_MS : E_MS);
    generateSegment(0, E_MS);              // gap inside a letter (1E)
  }
  generateSegment(0, 2 * E_MS);            // gap between letters (3E in all)
}
console.log(shown);

// RIFF/WAVE, PCM, 16-bit mono
const data: u32 = <u32>(nAudio * 2);
putStr("RIFF");
put(36 + data, 4);
putStr("WAVEfmt ");
put(16, 4); put(1, 2); put(1, 2); put(RATE, 4); put(RATE * 2, 4); put(2, 2); put(16, 2);
putStr("data");
put(data, 4);
for (let i = 0; i < nAudio; i++) put(<u32>(<u16>audio[i]), 2);
let sum: u32 = 0;
for (let i = 0; i < pos; i++) sum += wav[i];
if (!writeBytesFile("morse.wav", wav, pos)) {
  process.exit(1);
}
console.log("Wrote morse.wav: " + pos.toString() + " bytes, checksum " + sum.toString());
