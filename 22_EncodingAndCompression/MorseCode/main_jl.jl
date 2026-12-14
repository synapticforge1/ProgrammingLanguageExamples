# Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data: it keeps the char2morse Dict and the sendmorse/sendmorseword/sendmorsechar steps, but writes morse.wav (D32) instead of playing through PortAudio. See ATTRIBUTION.md.

const char2morse = Dict(
      '!' => "---.", '"' => ".-..-.", '$' => "...-..-", '\'' => ".----.",
      '(' => "-.--.", ')' => "-.--.-", '+' => ".-.-.", ',' => "--..--",
      '-' => "-....-", '.' => ".-.-.-", '/' => "-..-.", '0' => "-----",
      '1' => ".----", '2' => "..---", '3' => "...--", '4' => "....-", '5' => ".....",
      '6' => "-....", '7' => "--...", '8' => "---..", '9' => "----.", ':' => "---...",
      ';' => "-.-.-.", '=' => "-...-", '?' => "..--..", '@' => ".--.-.", 'A' => ".-",
      'B' => "-...", 'C' => "-.-.", 'D' => "-..", 'E' => ".", 'F' => "..-.",
      'G' => "--.", 'H' => "....", 'I' => "..", 'J' => ".---", 'K' => "-.-",
      'L' => ".-..", 'M' => "--", 'N' => "-.", 'O' => "---", 'P' => ".--.",
      'Q' => "--.-", 'R' => ".-.", 'S' => "...", 'T' => "-", 'U' => "..-",
      'V' => "...-", 'W' => ".--", 'X' => "-..-", 'Y' => "-.--", 'Z' => "--..",
      '[' => "-.--.", ']' => "-.--.-", '_' => "..--.-")

const E_MS = 50       # element time in ms
const FREQ = 1280     # tone frequency in Hz
const RATE = 44100

const audio = Int16[]

# Integer-only samples (a triangle wave) so every language writes the same bytes.
function sendmorsesound(freq, duration_ms)
    count = RATE * duration_ms ÷ 1000
    for i in 0:count-1
        s = 0
        if freq != 0
            p = i * freq % RATE
            s = 2 * (p < 11025 ? p : p < 33075 ? 22050 - p : p - RATE)
        end
        push!(audio, Int16(s))
    end
end

const shown = IOBuffer()

dit() = (sendmorsesound(FREQ, E_MS); sendmorsesound(0, E_MS))
dah() = (sendmorsesound(FREQ, 3 * E_MS); sendmorsesound(0, E_MS))
function sendmorsechar(c)
    code = get(char2morse, c, "?")
    print(shown, code, " ")
    for d in code
        d == '-' ? dah() : dit()
    end
    sendmorsesound(0, 2 * E_MS)       # gap between letters (3E in all)
end
function sendmorseword(w)
    for c in w
        sendmorsechar(c)
    end
    sendmorsesound(0, 4 * E_MS)       # gap between words (7E in all)
    print(shown, "   ")
end
sendmorse(msg) = for word in split(uppercase(strip(msg)), ' ')
    sendmorseword(word)
end

message = "The red fox chased the black sheep."
println("Message: ", message)
sendmorse(message)
println(String(take!(shown)))

# RIFF/WAVE, PCM, 16-bit mono
data = length(audio) * 2
wav = IOBuffer()
write(wav, b"RIFF", UInt32(36 + data), b"WAVEfmt ", UInt32(16), UInt16(1), UInt16(1),
      UInt32(RATE), UInt32(RATE * 2), UInt16(2), UInt16(16), b"data", UInt32(data))
for s in audio
    write(wav, htol(s))
end
bytes = take!(wav)
write("morse.wav", bytes)
println("Wrote morse.wav: ", length(bytes), " bytes, checksum ", sum(UInt32, bytes))
