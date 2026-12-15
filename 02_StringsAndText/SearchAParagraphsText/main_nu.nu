# Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let raw_text = (open --raw rsc/Traceback.txt | str replace --all "\r\n" "\n")
for p in ($raw_text | split row "\n\n") {
    if ($p | str contains "SystemError") {
        let index = ($p | str index-of "Traceback (most recent call last):")
        if $index != -1 {
            print ($p | str substring $index..)
            print "----------------"
        }
    }
}
