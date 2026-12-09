# Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def data [dw01_extra: string] {
    [
        "des_system_lib std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee"
        $"dw01 ieee dw01 dware gtech ($dw01_extra)"
        "dw02 ieee dw02 dware"
        "dw03 std synopsys dware dw03 dw02 dw01 ieee gtech"
        "dw04 dw04 ieee dw01 dware gtech"
        "dw05 dw05 ieee dware"
        "dw06 dw06 ieee dware"
        "dw07 ieee dware"
        "dware ieee dware"
        "gtech ieee gtech"
        "ramlib std ieee"
        "std_cell_lib ieee std_cell_lib"
        "synopsys"
    ]
}

# Kahn's algorithm, one dependency level at a time (each level sorted alphabetically).
# Returns the list of levels, or an empty list when the dependencies cannot be ordered.
def levels [lines: list<string>] {
    # records of {lib, deps}; self dependencies dropped, dependents-only items added with no deps
    let rows = ($lines | each {|l|
        let p = ($l | split row " " | where {|x| $x != "" })
        {lib: ($p | first), deps: ($p | skip 1 | where {|d| $d != ($p | first) })}
    })
    let all_names = ($rows | each {|r| [$r.lib] ++ $r.deps } | flatten | uniq | sort)
    mut done = []
    mut result = []
    while ($done | length) < ($all_names | length) {
        let d = $done
        let ready = ($all_names | where {|n|
            not ($n in $d) and (
                $rows | where lib == $n | all {|r| $r.deps | all {|x| $x in $d } }
            )
        })
        if ($ready | is-empty) { return [] }
        $done = ($done ++ $ready)
        $result = ($result ++ [($ready | str join " ")])
    }
    $result
}

print "Compile order, one dependency level per line:"
for it in (levels (data "") | enumerate) {
    print $"($it.index + 1): ($it.item)"
}
print "\nWith dw04 added to the dependencies of dw01:"
if (levels (data "dw04") | is-empty) {
    print "unorderable: dependency cycle detected"
} else {
    print "orderable"
}
