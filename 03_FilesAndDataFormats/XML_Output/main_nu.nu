# Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Uses Nu's `to xml`; --partial-escape keeps ' and " as they are (only & < > are escaped in text).
def character [name: string, remark: string] {
    {tag: Character, attributes: {name: $name}, content: [{tag: null, attributes: null, content: $remark}]}
}

def characters-to-xml [names: list<string>, remarks: list<string>] {
    {
        tag: CharacterRemarks
        attributes: {}
        content: ($names | zip $remarks | each {|p| character $p.0 $p.1 })
    } | to xml --indent 4 --partial-escape
}

let names = ["April" "Tam O'Shanter" "Emily"]
let remarks = [
    "Bubbly: I'm > Tam and <= Emily"
    "Burns: \"When chapman billies leave the street ...\""
    "Short & shrift"
]
print (characters-to-xml $names $remarks)
