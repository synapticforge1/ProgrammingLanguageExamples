# Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def show [s: string] {
    print $"'($s | str replace -a (char tab) '\t' | str replace -a (char cr) '\r' | str replace -a (char nl) '\n')'"
}

let text = " \t \r \n String with spaces  \t  \r  \n  "
show $text
# leading (left):
show ($text | str trim -l)
# trailing (right):
show ($text | str trim -r)
# both:
show ($text | str trim)
