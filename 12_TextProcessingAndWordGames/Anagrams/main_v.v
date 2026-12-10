// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import os

fn main(){
    words := os.read_lines('rsc/unixdict.txt')!
    mut m := map[string][]string{}
    mut order := []string{} // keys in first-seen order, so the output is deterministic
    mut ma := 0
    for word in words {
        mut letters := word.split('')
        letters.sort()
        sorted_word := letters.join('')
        if sorted_word in m {m[sorted_word] << word}
        else {
            m[sorted_word] = [word]
            order << sorted_word
        }
        if m[sorted_word].len > ma {ma = m[sorted_word].len}
    }
    for k in order {
        a := m[k]
        if a.len == ma {println(a)}
    }
}
