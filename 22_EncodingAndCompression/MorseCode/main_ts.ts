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

function generateSegment(freq: number, durationMs: number): Float32Array {
    const numSamples = Math.floor(SAMPLE_RATE * (durationMs / 1000));
    const samples = new Float32Array(numSamples);
    for (let i = 0; i < numSamples; i++) {
        samples[i] = freq === 0 ? 0 : Math.sin(2 * Math.PI * freq * i / SAMPLE_RATE);
    }
    const fadeLen = Math.floor(SAMPLE_RATE * 0.005); 
    for (let i = 0; i < fadeLen && i < samples.length; i++) {
        const index = samples.length - 1 - i;
        samples[index] *= (i / fadeLen);
    }
    return samples;
}

// Helper to encode Float32Array to 16-bit PCM WAV
function encodeWav(samples: Float32Array): Uint8Array {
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
        view.setInt16(44 + i * 2, Math.max(-1, Math.min(1, samples[i])) * 0x7FFF, true);
    }
    return new Uint8Array(buffer);
}

let fullAudio = new Float32Array(0);
function appendAudio(newSegment: Float32Array) {
    const combined = new Float32Array(fullAudio.length + newSegment.length);
    combined.set(fullAudio);
    combined.set(newSegment, fullAudio.length);
    fullAudio = combined;
}

const message = "The red fox chased the black sheep.";
console.log(`Building audio for: ${message}`);

for (const word of message.toUpperCase().split(" ")) {
    for (const char of word) {
        const code = char2morse[char] || "";
        for (const symbol of code) {
            appendAudio(generateSegment(FREQ, symbol === "-" ? E_MS * 3 : E_MS));
            appendAudio(generateSegment(0, E_MS)); 
        }
        appendAudio(generateSegment(0, E_MS * 2)); 
    }
    appendAudio(generateSegment(0, E_MS * 4)); 
}

const wavData = encodeWav(fullAudio);
const tempFile = await Deno.makeTempFile({ suffix: ".wav" });
await Deno.writeFile(tempFile, wavData);

console.log("Playing Morse Code...");
// On Windows, 'powershell' can play WAVs natively without extra installs
const process = new Deno.Command("powershell", {
    args: ["-c", `(New-Object Media.SoundPlayer '${tempFile}').PlaySync()`]
});
await process.output();
await Deno.remove(tempFile);
console.log("[Done]");