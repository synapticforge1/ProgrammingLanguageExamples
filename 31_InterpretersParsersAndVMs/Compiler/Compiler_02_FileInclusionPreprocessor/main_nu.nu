# Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Syntax: include("file") with whitespace on both sides; one pass, no nested includes. Reads argv[1] or rsc/input.txt.
def main [infile?: string] {
    let path = if $infile == null { "rsc/input.txt" } else { $infile }
    mut rest = (open --raw $path)
    mut output = ""
    loop {
        let m = ($rest | parse -r '(?s)^(?P<pre>.*?\s)include\("(?P<name>[^"]+)"\)(?P<post>\s)(?P<rest>.*)$')
        if ($m | is-empty) { break }
        let row = ($m | first)
        let content = (try { open --raw $row.name } catch { null })
        if $content == null {
            print -e $"Warning: unable to open ($row.name)"
            $output = $output + $row.pre + 'include("' + $row.name + '")' + $row.post
        } else {
            $output = $output + $row.pre + $content + $row.post
        }
        $rest = $row.rest
    }
    print -n ($output + $rest)
}
