# Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
# Transliterated from main_py.py (Rosetta Code has no Julia solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const PAD = "rsc/pad.1tp"          # the task's Wikipedia example pad (never changed)
const COPY = "otp_demo.1tp"     # temporary working copy, deleted at the end
const MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON"

# Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
letters(s) = filter(c -> 'A' <= c <= 'Z', uppercase(s))

# Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
shift(text, key, sign) = String([Char(mod(Int(c) - 65 + sign * (Int(k) - 65), 26) + 65) for (c, k) in zip(text, key)])

read_lines(path) = split(chomp(read(path, String)), "\n")

write_lines(path, lines) = write(path, join(lines, "\n") * "\n")

# Use the next unused pad line: return its index and mark it used with '-'.
function use_key!(lines)
    i = findfirst(l -> startswith(l, " "), lines)
    i === nothing && error("pad is all used up")
    lines[i] = "-" * lines[i][2:end]
    return i
end

cp(PAD, COPY; force = true)
lines = String.(read_lines(COPY))
used = count(l -> startswith(l, "-"), lines)
println("Pad copy $COPY: $(length(lines)) lines, $used used")

plain = letters(MESSAGE)
println("Message    : $MESSAGE")
println("Plaintext  : $plain")

idx = use_key!(lines)
key = letters(lines[idx])[1:length(plain)]
println("Pad line   : $idx")
println("Key letters: $key")
cipher = shift(plain, key, 1)
println("Ciphertext : $cipher")
write_lines(COPY, lines)

println("Pad copy after encryption:")
for line in read_lines(COPY)
    println(rstrip(line))
end

# The receiver's side: the same pad line, now marked used, decrypts the message.
lines2 = String.(read_lines(COPY))
key2 = letters(lines2[idx])[1:length(cipher)]
println("Decrypted  : ", shift(cipher, key2, -1))

rm(COPY)
println("Pad copy deleted.")
