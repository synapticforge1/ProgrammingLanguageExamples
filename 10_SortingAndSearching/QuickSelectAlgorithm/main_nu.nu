# Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def select-kth [v: list<int>, kk: int] {
  mut a = $v
  mut k = $kk
  mut left = 0
  mut right = (($a | length) - 1)
  loop {
    if $left == $right { return ($a | get $left) }
    let p = (($left + $right) // 2)
    let pivot = ($a | get $p)
    # partition: move pivot to the end, then gather smaller values at the front
    let tmp = ($a | get $right)
    $a = ($a | update $p $tmp | update $right $pivot)
    mut store = $left
    for i in $left..<$right {
      if ($a | get $i) < $pivot {
        let x = ($a | get $store)
        let y = ($a | get $i)
        $a = ($a | update $store $y | update $i $x)
        $store += 1
      }
    }
    let x = ($a | get $right)
    let y = ($a | get $store)
    $a = ($a | update $right $y | update $store $x)
    let dist = ($store - $left)
    if $dist == $k { return ($a | get $store) }
    if $k < $dist {
      $right = ($store - 1)
    } else {
      $k = ($k - $dist - 1)
      $left = ($store + 1)
    }
  }
}

let v = [9 8 7 6 5 0 1 2 3 4]
let res = (0..<10 | each { |i| select-kth $v $i } | each { into string } | str join ", ")
print $"[($res)]"
