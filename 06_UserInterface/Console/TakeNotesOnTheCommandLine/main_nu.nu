# Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def main [...notes: string] {
    if ($notes | is-empty) {
        if ("notes.txt" | path exists) {
            open --raw notes.txt | print --no-newline
        }
    } else {
        let stamp = (date now | format date "%Y-%m-%dT%H:%M:%S")
        $"($stamp)\n\t($notes | str join ' ')\n" | save --append notes.txt
    }
}
