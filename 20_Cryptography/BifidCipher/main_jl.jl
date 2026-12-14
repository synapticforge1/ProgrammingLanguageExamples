# Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
polybius(text) = Char.(reshape(Int.(collect(text)), isqrt(length(text)), :)')

# Letters that are not in the square (spaces) are ignored.
keep(message, poly) = [c for c in message if c in poly]

function encrypt(message, poly)
    positions = [findall(==(c), poly)[1] for c in keep(message, poly)]
    numbers = vcat([c[1] for c in positions], [c[2] for c in positions])
    return String([poly[numbers[i], numbers[i+1]] for i in 1:2:length(numbers)-1])
end

function decrypt(message, poly)
    msg = keep(message, poly)
    n = length(msg)
    positions = [findall(==(c), poly)[1] for c in msg]
    numbers = reduce(vcat, [[c[1], c[2]] for c in positions])
    return String([poly[numbers[i], numbers[i+n]] for i in 1:n])
end

# Print the square the way Python's pprint prints a tuple of tuples.
function display_square(poly)
    n = size(poly, 1)
    for r in 1:n
        cells = join(["'$(poly[r, c])'" for c in 1:n], ", ")
        println((r == 1 ? "((" : " (") * cells * (r == n ? "))" : "),"))
    end
end

text = "The invasion will start on the first of January"
for (key, message) in [("ABCDEFGHIKLMNOPQRSTUVWXYZ", "ATTACKATDAWN"),
                       ("BGWKZQPNDSIOAXEFCLUMTHYVR", "FLEEATONCE"),
                       ("ABCDEFGHIKLMNOPQRSTUVWXYZ", "FLEEATONCE"),
                       ("PLAYFIREXMBCDGHKNOQSTUVWZ", replace(uppercase(text), 'J' => 'I')),
                       ("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", uppercase(text))]
    poly = polybius(key)
    encrypted = encrypt(message, poly)
    decrypted = decrypt(encrypted, poly)
    display_square(poly)
    println("Message  : $message")
    println("Encrypted: $encrypted")
    println("Decrypted: $decrypted")
    println()
end
