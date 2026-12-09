# Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def bead-sort [list: list<int>] {
    mut a = $list
    let n = ($a | length)
    let mx = ($a | math max)
    mut beads = (0..<($n * $mx) | each { 0 })
    for i in 0..<$n {
        let v = ($a | get $i)
        for j in 0..<$v {
            $beads = ($beads | update ($i * $mx + $j) 1)
        }
    }
    for j in 0..<$mx {
        mut sum = 0
        for i in 0..<$n {
            $sum = $sum + ($beads | get ($i * $mx + $j))
            $beads = ($beads | update ($i * $mx + $j) 0)
        }
        for i in ($n - $sum)..<$n {
            $beads = ($beads | update ($i * $mx + $j) 1)
        }
    }
    for i in 0..<$n {
        mut j = 0
        while $j < $mx and ($beads | get ($i * $mx + $j)) == 1 {
            $j = $j + 1
        }
        $a = ($a | update $i $j)
    }
    $a
}

let x = [5 3 1 7 4 1 1 20]
print ($x | str join " ")
print (bead-sort $x | str join " ")
