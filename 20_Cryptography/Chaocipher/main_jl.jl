# Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const leftalphabet = "HXUCZVAMDSLKPEFJRIGTWOBNYQ"
const rightalphabet = "PTLNBQDEOYSFAVZKGJRIHWXUMC"

function chacocoding(text, encoding, verbose=false)
    left, right = Vector{Char}(leftalphabet), Vector{Char}(rightalphabet)
    len, coded = length(text), similar(Vector{Char}(text))
    if verbose
        println("======================================================")
        println("          left:                     right: ")
        println("======================================================")
        println(String(left), " ", String(right), "\n")
    end
    for i in 1:len
        n = indexin(text[i], encoding ? right : left)[1]
        coded[i] = encoding ? left[n] : right[n]
        left .= circshift(left, -n + 1)
        left[2:14] .= circshift(left[2:14], -1)
        right .= circshift(right, -n)
        right[3:14] .= circshift(right[3:14], -1)
        verbose && println(String(left), " ", String(right))
    end
    String(coded)
end

function testchacocipher(txt)
    println("L: $leftalphabet")
    println("R: $rightalphabet")
    println("I: $txt")
    encoded = chacocoding(txt, true)
    println("O: $encoded\n")
    chacocoding(txt, true, true)
    decoded = chacocoding(encoded, false)
    println("\nD: $decoded")
end

testchacocipher("WELLDONEISBETTERTHANWELLSAID")
