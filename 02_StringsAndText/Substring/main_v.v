// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
    str := "abcdefgh"
    find_char := "d"
    find_string := "cd"
    n := 2
    m := 3

//  starting from n characters in and of m length
    println(str.substr(n - 1, (n - 1) + m))

//  starting from n characters in, up to the end of the string
    println(str.substr(n - 1, str.len))

//  whole string minus last character
    println(str.substr(0, str.len - 1))

//  starting from a known character within the string and of m length // returns nothing if not found
    println(str.substr(str.index(find_char) or {return}, (str.index(find_char) or {return}) + m))

//  starting from a known substring within the string and of m length // returns nothing if not found
    println(str.substr(str.index(find_string) or {return}, (str.index(find_string) or {return}) + m))
}
