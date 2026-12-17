# Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no objects or method-missing hook: an "object" is a record of closures, and call answers a name not in it.
let example = {
    foo: {|| print "this is foo" }
    bar: {|| print "this is bar" }
}

def call [obj: record, name: string, ...args: string] {
    if $name in ($obj | columns) {
        do ($obj | get $name)
    } else {
        print $"tried to handle unknown method ($name)"
        if ($args | length) > 0 {
            let comma = if ($args | length) == 1 { "," } else { "" }
            let joined = ($args | str join "', '")
            print $"it had arguments: \('($joined)'($comma)\)"
        }
    }
}

call $example foo
call $example bar
call $example grill
call $example ding dong
