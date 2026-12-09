# Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# One background job per value: sleep value*50 ms, then send the value to the main job.
def sleep-sort [list: list<int>] {
    for v in $list {
        job spawn { sleep ($v * 50ms); $v | job send 0 }
    }
    $list | each { job recv }
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [3, 1, 4, 1, 5, 9, 2, 6]
print (show $a)
print (show (sleep-sort $a))
