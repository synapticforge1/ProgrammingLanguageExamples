// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func wrap(_ text: String, _ lineWidth: Int) -> String {
    let words = text.split(separator: " ", omittingEmptySubsequences: false)
    var wrapped = String(words[0])
    var spaceLeft = lineWidth - words[0].count
    for word in words.dropFirst() {
        if word.count + 1 > spaceLeft {
            wrapped += "\n" + word
            spaceLeft = lineWidth - word.count
        } else {
            wrapped += " " + word
            spaceLeft -= 1 + word.count
        }
    }
    return wrapped
}

let txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour."

print(wrap(txt, 75))
print("")
print(wrap(txt, 45))
print("")
print(wrap(txt, 85))
