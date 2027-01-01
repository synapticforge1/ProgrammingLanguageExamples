# Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
# Transliterated from main_go.go (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu values are immutable: updating one element of a list copies the whole list (about 7 ms for 100,000 items), which
# makes the array version of Ukkonen's algorithm far too slow. The node and child tables therefore live in Nu's
# in-memory SQLite database (stor), where one element is changed in place; the finished tree is read back as lists.

# node: id, start, end, suffix link (an end of -2 means "the current leafEnd"); edge: key = parent * alphabet + char, child
def ins-node [db: any, n: int, s: int, e: int] {
  $db | query db $"insert into node values \(($n), ($s), ($e), 0\)" | ignore
}

def put-edge [db: any, key: int, child: int] {
  $db | query db $"insert or replace into edge values \(($key), ($child)\)" | ignore
}

def set-link [db: any, n: int, l: int] {
  $db | query db $"update node set lk = ($l) where id = ($n)" | ignore
}

def get-link [db: any, n: int] {
  $db | query db $"select lk from node where id = ($n)" | get lk | first
}

# the child under a key, with its start and end, or null
def lookup [db: any, key: int] {
  let r = ($db | query db $"select e.child as child, n.st as st, n.en as en from edge e join node n on n.id = e.child where e.key = ($key)")
  if ($r | is-empty) { null } else { $r | first }
}

# longest repeated substring: the deepest internal node found first, children in character order
def dfs [kids: list, elen: list, size: int, n: int, lh: int, best: record] {
  let k = ($kids | get $n)
  if $k == null {
    let depth = $lh - ($elen | get $n)
    if $best.h < $depth { {h: $depth, idx: ($size - $lh)} } else { $best }
  } else {
    mut b = $best
    for ch in ($k | split row "," | into int) {
      $b = (dfs $kids $elen $size $ch ($lh + ($elen | get $ch)) $b)
    }
    $b
  }
}

let tests = ["GEEKSFORGEEKS$" "AAAAAAAAAA$" "ABCDEFG$" "ABABABA$" "ATCGATCGA$" "banana$" "abcpqrabpqpq$" "pqrpqpqabab$"]
let pi = (open --raw rsc/piDigits.txt | str trim)
let cases = (
  ($tests | each {|t| {label: $t, text: $t, alphabet: 128, pi: false}}) ++
  ([1000 10000 100000] | each {|n| {label: $"first ($n) d.p. of Pi", text: $"($pi | str substring 0..<$n)$", alphabet: 58, pi: true}})
)

stor create --table-name node --columns {id: int, st: int, en: int, lk: int}
stor create --table-name edge --columns {key: int, child: int}
let db = (stor open)
$db | query db "drop table node" | ignore
$db | query db "drop table edge" | ignore
$db | query db "create table node(id integer primary key, st int, en int, lk int)" | ignore
$db | query db "create table edge(key integer primary key, child int)" | ignore

print "Longest Repeated Substring in:\n"
for case in $cases {
  if $case.label == "first 1000 d.p. of Pi" { print "" }
  let t0 = (date now)
  let text = $case.text
  let tx = ($text | split chars | each {|ch| $ch | into binary | into int})
  let size = ($tx | length)
  let m = $case.alphabet
  $db | query db "delete from node" | ignore
  $db | query db "delete from edge" | ignore

  mut node_count = 1
  ins-node $db 0 (-1) (-1)
  mut active_node = 0
  mut active_edge = -1
  mut active_length = 0
  mut remaining = 0
  mut last_new = -1
  mut leaf_end = -1
  for pos in 0..<$size {
    let c = ($tx | get $pos)
    $leaf_end = $pos
    $remaining += 1
    $last_new = -1
    while $remaining > 0 {
      if $active_length == 0 { $active_edge = $pos }
      let key = $active_node * $m + ($tx | get $active_edge)
      let r = (lookup $db $key)
      if $r == null {
        let leaf = $node_count
        $node_count += 1
        ins-node $db $leaf $pos (-2)
        put-edge $db $key $leaf
        if $last_new != -1 {
          set-link $db $last_new $active_node
          $last_new = -1
        }
      } else {
        let next = $r.child
        let elen = (if $r.en == -2 { $leaf_end } else { $r.en }) - $r.st + 1
        if $active_length >= $elen {
          $active_edge += $elen
          $active_length -= $elen
          $active_node = $next
          continue
        }
        if ($tx | get ($r.st + $active_length)) == $c {
          if $last_new != -1 and $active_node != 0 {
            set-link $db $last_new $active_node
            $last_new = -1
          }
          $active_length += 1
          break
        }
        let split = $node_count
        $node_count += 1
        ins-node $db $split $r.st ($r.st + $active_length - 1)
        put-edge $db $key $split
        let leaf = $node_count
        $node_count += 1
        ins-node $db $leaf $pos (-2)
        put-edge $db ($split * $m + $c) $leaf
        let new_start = $r.st + $active_length
        $db | query db $"update node set st = ($new_start) where id = ($next)" | ignore
        put-edge $db ($split * $m + ($tx | get $new_start)) $next
        if $last_new != -1 { set-link $db $last_new $split }
        $last_new = $split
      }
      $remaining -= 1
      if $active_node == 0 and $active_length > 0 {
        $active_length -= 1
        $active_edge = $pos - $remaining + 1
      } else if $active_node != 0 {
        $active_node = (get-link $db $active_node)
      }
    }
  }

  # read the finished tree back: edge length of each node and its children (in character order)
  let elen = ($db | query db $"select case when en = -2 then ($size - 1) else en end - st + 1 as l from node order by id" | get l)
  let kids = ($db | query db $"select \(select group_concat\(child\) from edge where key >= id * ($m) and key < \(id + 1\) * ($m)\) as k from node order by id" | get k)
  let best = (dfs $kids $elen $size 0 0 {h: 0, idx: 0})
  let shown = if $case.pi { $case.label } else { $text }
  if $best.h == 0 {
    print $"  ($shown) is: No repeated substring"
  } else {
    print $"  ($shown) is: ($text | str substring $best.idx..<($best.idx + $best.h))"
  }
  if $case.pi { print -e $"  \(this took (((date now) - $t0) / 1ms | math round)ms\)" }
}
print "\nTimings are written to stderr."
