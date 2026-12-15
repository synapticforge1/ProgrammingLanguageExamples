# Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
# Transliterated from main_go.go (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def wrap [text: string, line_width: int] {
    let words = $text | split row ' '
    mut wrapped = ($words | first)
    mut space_left = $line_width - ($wrapped | str length)
    for word in ($words | skip 1) {
        let len = ($word | str length)
        if ($len + 1) > $space_left {
            $wrapped = $wrapped + "\n" + $word
            $space_left = $line_width - $len
        } else {
            $wrapped = $wrapped + " " + $word
            $space_left = $space_left - 1 - $len
        }
    }
    $wrapped
}

let txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour."

print (wrap $txt 75)
print ""
print (wrap $txt 45)
print ""
print (wrap $txt 85)
