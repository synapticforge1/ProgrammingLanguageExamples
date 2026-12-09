# Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
# Written for this collection from the task description (Rosetta Code has no Nu solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
# merge two sorted lists
def strand-sort-range [x: list<int>, y: list<int>] {
    mut out = []
    mut i = 0
    mut j = 0
    while ($i < ($x | length)) and ($j < ($y | length)) {
        if ($x | get $i) <= ($y | get $j) {
            $out = ($out | append ($x | get $i))
            $i = $i + 1
        } else {
            $out = ($out | append ($y | get $j))
            $j = $j + 1
        }
    }
    $out | append ($x | skip $i) | append ($y | skip $j)
}

# repeatedly pull an ascending strand out of the input and merge it into the result
def strand-sort [list: list<int>] {
    mut rem = $list
    mut res: list<int> = []
    while ($rem | length) > 0 {
        mut sub = [($rem | first)]
        mut keep = []
        for x in ($rem | skip 1) {
            if $x >= ($sub | last) {
                $sub = ($sub | append $x)
            } else {
                $keep = ($keep | append $x)
            }
        }
        $rem = $keep
        $res = (strand-sort-range $res $sub)
    }
    $res
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print (show $a)
print (show (strand-sort $a))
