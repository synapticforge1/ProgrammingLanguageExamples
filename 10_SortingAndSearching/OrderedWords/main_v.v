// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import os

fn main() {
    words := os.read_file("rsc/unixdict.txt") or {println(err) exit(-1)}.split_into_lines()
    mut longest_len := 0
    mut longest := []string{}
    mut u_word := []u8{}
    for word in words {
        for chars in word {u_word << chars}
        u_word.sort()
        if word.len > longest_len {
            if word == u_word.bytestr() {
                longest_len = word.len
                longest.clear()
                longest << word
            }
        } 
        else if word.len == longest_len {
            if word == u_word.bytestr() {longest << word}
        }
        u_word.clear()
    }
    println(longest.join("\n"))
}
