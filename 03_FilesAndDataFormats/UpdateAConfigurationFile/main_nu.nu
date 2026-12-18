# Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Works in a fresh work_nu/ folder (D82): copies rsc/config.txt there, updates that file in place, prints it back and removes work_nu/ (retries removal: Windows can briefly hold a deleted file).

# Set an option (added at the end when it is missing); the list of entries comes in on the pipeline.
def set-option [name: string, value: any, disabled: bool] {
    let items = $in
    let up = ($name | str uppercase)
    if ($items | any {|e| $e.opt and $e.text == $up}) {
        $items | each {|e| if ($e.opt and $e.text == $up) { ($e | update value $value | update disabled $disabled) } else { $e } }
    } else {
        $items | append {text: $up, value: $value, opt: true, disabled: $disabled}
    }
}

def render [e: record] {
    if $e.opt {
        let prefix = if $e.disabled { "; " } else { "" }
        let suffix = if ($e.value == null) { "" } else { " " + $e.value }
        $prefix + $e.text + $suffix
    } else {
        $e.text
    }
}

# Remove the work folder, retrying (Windows can briefly hold a deleted file).
def remove-work [] {
    for _ in 1..50 {
        try { rm -r -f work_nu }
        let there = (try { "work_nu" | path exists } catch { true })
        if not $there { return }
        sleep 20ms
    }
    rm -r -f work_nu
}

remove-work
mkdir work_nu
cp rsc/config.txt work_nu/config.txt

let items = (open --raw work_nu/config.txt | lines | reduce --fold [] {|line, acc|
    # keep printable ASCII (and white space) only, like Python's string.printable
    let s = ($line | str trim | str replace --all --regex '[^\x09-\x0d\x20-\x7e]' '')
    let m = ($s | parse --regex '^\s*(?<d>;*)\s*(?<name>\w+)(?:\s+(?<v>.+?))?\s*$')
    if ($m | is-empty) {
        if ($s | str starts-with ';') { $acc } else { $acc | append {text: ($line | str trim --right), value: null, opt: false, disabled: false} }
    } else {
        let r = ($m | first)
        let name = ($r.name | str uppercase)
        if ($acc | any {|e| $e.opt and $e.text == $name}) {
            $acc
        } else {
            $acc | append {text: $name, value: (if ($r.v == "") { null } else { $r.v }), opt: true, disabled: ($r.d != "")}
        }
    }
})

$items
| set-option needspeeling null true
| set-option seedsremoved null false
| set-option numberofbananas "1024" false
| set-option numberofstrawberries "62000" false
| each {|e| render $e }
| str join "\n"
| save --raw --force work_nu/config.txt
"\n" | save --raw --append work_nu/config.txt

open --raw work_nu/config.txt | print --no-newline
remove-work
