# Original example from this collection (not a Rosetta Code task): Bucket sort
# Transliterated from main_py.py.
# Nu lists are immutable, so insertion-sort returns a new list.
def insertion-sort [list: list<float>] {
    mut bucket = $list
    for i in 1..<($list | length) {
        let value = ($bucket | get $i)
        mut j = $i - 1
        while $j >= 0 and $value < ($bucket | get $j) {
            $bucket = ($bucket | update ($j + 1) ($bucket | get $j))
            $j = $j - 1
        }
        $bucket = ($bucket | update ($j + 1) $value)
    }
    $bucket
}

def bucket-sort [input: list<float>] {
    # Find the maximum value; it and the length of the list decide which value goes into which bucket
    let n = ($input | length)
    let size = ($input | math max) / $n

    # Create n empty buckets
    mut buckets = (0..<$n | each { [] })

    # Put the values into the buckets based on the size
    for x in $input {
        let t = ($x / $size | into int)
        let j = (if $t != $n { $t } else { $n - 1 })
        $buckets = ($buckets | update $j ($buckets | get $j | append $x))
    }

    # Sort the values within each bucket, and join the sorted buckets into a single list
    $buckets | each {|bucket| insertion-sort $bucket } | flatten
}

def text [numbers: list<float>] {
    "[" + ($numbers | each { into string --decimals 2 } | str join ", ") + "]"
}

# The numbers must be 0 or more, with at least one above 0
for input in [
    [1.20 0.22 0.43 0.36 0.39 0.27]
    [29.0 3.0 11.5 7.0 3.0 50.0 18.25 25.0 0.0 7.0]
] {
    print "ORIGINAL LIST:"
    print (text $input)
    print "SORTED LIST:"
    print (text (bucket-sort $input))
}
