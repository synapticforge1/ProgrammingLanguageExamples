// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import encoding.hex
fn decode(s string) ![]u8 {
    return hex.decode(s)
}

// V's standard library has no Unicode character names.
fn name_of(r rune) string {
    return match r {
        `A` { 'LATIN CAPITAL LETTER A' }
        `ö` { 'LATIN SMALL LETTER O WITH DIAERESIS' }
        `Ж` { 'CYRILLIC CAPITAL LETTER ZHE' }
        `€` { 'EURO SIGN' }
        `𝄞` { 'MUSICAL SYMBOL G CLEF' }
        else { '' }
    }
}

fn main() {
    println('Char  Name                                 Unicode  UTF-8         Decoded')
    for codepoint in [`A`, `ö`, `Ж`, `€`, `𝄞`] {
        encoded := codepoint.bytes().hex()
        decoded := decode(encoded)!
        mut spaced := ''
        for i := 0; i < encoded.len; i += 2 {
            if i > 0 {
                spaced += ' '
            }
            spaced += encoded[i..i + 2].to_upper()
        }
        n := if int(codepoint) <= 0xFFFF { 4 } else { 5 }
        m := if int(codepoint) <= 0xFFFF { 12 } else { 11 }
        cp := '${int(codepoint):05X}'
        println('${codepoint}${' '.repeat(n - 1)}  ${name_of(codepoint):-35}  U+${cp}  ${spaced}${' '.repeat(m - spaced.len)}  ${decoded.bytestr()}')
    }
}
