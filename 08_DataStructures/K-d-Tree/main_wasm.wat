;; Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Points live in linear memory (3 f64 each); the tree is built over an index array by insertion-sorting each range on
;; the split coordinate (median in the middle), and searched with Moore's table 6.4 as in main_py.py. The query point is
;; stored as point 1000. The points come from the minstd generator (start 1), so every language gets the same ones.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. text constants (below)
  ;;   4096..   output buffer (flushed once at the end)
  ;;   8192..   points (1001 * 24 bytes)   33000.. idx   38000.. left   43000.. right   48000.. split  (i32 each)
  (global $out (mut i32) (i32.const 4096))
  (global $dims (mut i32) (i32.const 2))
  (global $state (mut i64) (i64.const 1))
  (global $PTS i32 (i32.const 8192))
  (global $IDX i32 (i32.const 33000))
  (global $LEFT i32 (i32.const 38000))
  (global $RIGHT i32 (i32.const 43000))
  (global $SPLIT i32 (i32.const 48000))

  (data (i32.const 1024) "Wikipedia example data:\n")                 ;; 24 bytes
  (data (i32.const 1056) "k-d tree with 1000 random 3D points:\n")    ;; 37 bytes
  (data (i32.const 1104) "Point:            ")                        ;; 18 bytes
  (data (i32.const 1128) "Nearest neighbor: ")                        ;; 18 bytes
  (data (i32.const 1152) "Distance:         ")                        ;; 18 bytes
  (data (i32.const 1176) "Nodes visited:    ")                        ;; 18 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_u64 (param $v i64) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  ;; v (>= 0) with 6 decimals: v scaled to millionths and rounded
  (func $put_f6 (param $v f64) (local $scaled i64) (local $div i64) (local $frac i64) (local $i i32)
    (local.set $scaled
      (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $v) (f64.const 1000000)))))
    (call $put_u64 (i64.div_u (local.get $scaled) (i64.const 1000000)))
    (call $putc (i32.const 46)) ;; '.'
    (local.set $frac (i64.rem_u (local.get $scaled) (i64.const 1000000)))
    (local.set $div (i64.const 100000))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 6)))
        (call $putc (i32.add (i32.const 48)
          (i32.wrap_i64 (i64.rem_u (i64.div_u (local.get $frac) (local.get $div)) (i64.const 10)))))
        (local.set $div (i64.div_u (local.get $div) (i64.const 10)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- points and tree arrays ----
  (func $coord (param $i i32) (param $k i32) (result f64)
    (f64.load (i32.add (global.get $PTS)
      (i32.add (i32.mul (local.get $i) (i32.const 24)) (i32.shl (local.get $k) (i32.const 3))))))

  (func $setc (param $i i32) (param $k i32) (param $v f64)
    (f64.store (i32.add (global.get $PTS)
      (i32.add (i32.mul (local.get $i) (i32.const 24)) (i32.shl (local.get $k) (i32.const 3))))
      (local.get $v)))

  (func $geti (param $base i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2)))))

  (func $seti (param $base i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; square of the euclidean distance between points i and j
  (func $sqd (param $i i32) (param $j i32) (result f64)
    (local $sum f64) (local $k i32) (local $d f64)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (global.get $dims)))
        (local.set $d (f64.sub (call $coord (local.get $i) (local.get $k))
                               (call $coord (local.get $j) (local.get $k))))
        (local.set $sum (f64.add (local.get $sum) (f64.mul (local.get $d) (local.get $d))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (local.get $sum))

  ;; stable insertion sort of idx[lo..hi) on coordinate dim
  (func $sort_range (param $lo i32) (param $hi i32) (param $dim i32)
    (local $i i32) (local $j i32) (local $x i32) (local $kx f64)
    (local.set $i (i32.add (local.get $lo) (i32.const 1)))
    (block $done
      (loop $outer
        (br_if $done (i32.ge_s (local.get $i) (local.get $hi)))
        (local.set $x (call $geti (global.get $IDX) (local.get $i)))
        (local.set $kx (call $coord (local.get $x) (local.get $dim)))
        (local.set $j (i32.sub (local.get $i) (i32.const 1)))
        (block $placed
          (loop $inner
            (br_if $placed (i32.lt_s (local.get $j) (local.get $lo)))
            (br_if $placed (i32.eqz (f64.gt
              (call $coord (call $geti (global.get $IDX) (local.get $j)) (local.get $dim))
              (local.get $kx))))
            (call $seti (global.get $IDX) (i32.add (local.get $j) (i32.const 1))
              (call $geti (global.get $IDX) (local.get $j)))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $inner)))
        (call $seti (global.get $IDX) (i32.add (local.get $j) (i32.const 1)) (local.get $x))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer))))

  ;; build the tree over idx[lo..hi): the median point (largest index with the median value) becomes the node;
  ;; returns its point index, or -1 for an empty range
  (func $build (param $lo i32) (param $hi i32) (param $split i32) (result i32)
    (local $m i32) (local $node i32) (local $s2 i32)
    (if (i32.ge_s (local.get $lo) (local.get $hi))
      (then (return (i32.const -1))))
    (call $sort_range (local.get $lo) (local.get $hi) (local.get $split))
    (local.set $m (i32.add (local.get $lo) (i32.div_s (i32.sub (local.get $hi) (local.get $lo)) (i32.const 2))))
    (block $found
      (loop $ties
        (br_if $found (i32.ge_s (i32.add (local.get $m) (i32.const 1)) (local.get $hi)))
        (br_if $found (i32.eqz (f64.eq
          (call $coord (call $geti (global.get $IDX) (i32.add (local.get $m) (i32.const 1))) (local.get $split))
          (call $coord (call $geti (global.get $IDX) (local.get $m)) (local.get $split)))))
        (local.set $m (i32.add (local.get $m) (i32.const 1)))
        (br $ties)))
    (local.set $node (call $geti (global.get $IDX) (local.get $m)))
    (local.set $s2 (i32.rem_u (i32.add (local.get $split) (i32.const 1)) (global.get $dims)))
    (call $seti (global.get $SPLIT) (local.get $node) (local.get $split))
    (call $seti (global.get $LEFT) (local.get $node)
      (call $build (local.get $lo) (local.get $m) (local.get $s2)))
    (call $seti (global.get $RIGHT) (local.get $node)
      (call $build (i32.add (local.get $m) (i32.const 1)) (local.get $hi) (local.get $s2)))
    (local.get $node))

  ;; Moore's table 6.4: nearest point, its squared distance, nodes visited; the target is point 1000
  (func $nn (param $kd i32) (param $maxd f64) (result i32 f64 i32)
    (local $s i32) (local $nearer i32) (local $further i32)
    (local $nearest i32) (local $dist f64) (local $nodes i32)
    (local $m f64) (local $d f64) (local $n2 i32) (local $d2 f64) (local $v2 i32)
    (if (i32.lt_s (local.get $kd) (i32.const 0))
      (then (return (i32.const -1) (f64.const inf) (i32.const 0))))
    (local.set $s (call $geti (global.get $SPLIT) (local.get $kd)))
    (if (f64.le (call $coord (i32.const 1000) (local.get $s)) (call $coord (local.get $kd) (local.get $s)))
      (then
        (local.set $nearer (call $geti (global.get $LEFT) (local.get $kd)))
        (local.set $further (call $geti (global.get $RIGHT) (local.get $kd))))
      (else
        (local.set $nearer (call $geti (global.get $RIGHT) (local.get $kd)))
        (local.set $further (call $geti (global.get $LEFT) (local.get $kd)))))
    (call $nn (local.get $nearer) (local.get $maxd))
    (local.set $nodes) (local.set $dist) (local.set $nearest)
    (local.set $nodes (i32.add (local.get $nodes) (i32.const 1)))
    (local.set $m (select (local.get $dist) (local.get $maxd) (f64.lt (local.get $dist) (local.get $maxd))))
    (local.set $d (f64.sub (call $coord (local.get $kd) (local.get $s)) (call $coord (i32.const 1000) (local.get $s))))
    (local.set $d (f64.mul (local.get $d) (local.get $d)))
    (if (f64.gt (local.get $d) (local.get $m))
      (then (return (local.get $nearest) (local.get $dist) (local.get $nodes))))
    (local.set $d (call $sqd (local.get $kd) (i32.const 1000)))
    (if (f64.lt (local.get $d) (local.get $dist))
      (then
        (local.set $nearest (local.get $kd))
        (local.set $dist (local.get $d))
        (local.set $m (local.get $d))))
    (call $nn (local.get $further) (local.get $m))
    (local.set $v2) (local.set $d2) (local.set $n2)
    (local.set $nodes (i32.add (local.get $nodes) (local.get $v2)))
    (if (f64.lt (local.get $d2) (local.get $dist))
      (then
        (local.set $nearest (local.get $n2))
        (local.set $dist (local.get $d2))))
    (local.get $nearest) (local.get $dist) (local.get $nodes))

  ;; ---- the demonstration ----
  (func $print_pt (param $label i32) (param $i i32) (local $k i32)
    (call $put_str (local.get $label) (i32.const 18))
    (call $putc (i32.const 91)) ;; '['
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (global.get $dims)))
        (if (i32.gt_u (local.get $k) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (call $put_f6 (call $coord (local.get $i) (local.get $k)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93)) ;; ']'
    (call $putc (i32.const 10)))

  (func $show (param $heading i32) (param $hlen i32) (param $root i32)
    (local $nearest i32) (local $dist f64) (local $nodes i32)
    (call $put_str (local.get $heading) (local.get $hlen))
    (call $print_pt (i32.const 1104) (i32.const 1000))
    (call $nn (local.get $root) (f64.const inf))
    (local.set $nodes) (local.set $dist) (local.set $nearest)
    (call $print_pt (i32.const 1128) (local.get $nearest))
    (call $put_str (i32.const 1152) (i32.const 18))
    (call $put_f6 (f64.sqrt (local.get $dist)))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 1176) (i32.const 18))
    (call $put_u64 (i64.extend_i32_u (local.get $nodes)))
    (call $putc (i32.const 10))
    (call $putc (i32.const 10)))

  ;; minstd generator (start 1)
  (func $rand (result f64)
    (global.set $state
      (i64.rem_u (i64.mul (global.get $state) (i64.const 48271)) (i64.const 2147483647)))
    (f64.div (f64.convert_i64_s (global.get $state)) (f64.const 2147483647)))

  ;; the Wikipedia points (2,3) (5,4) (9,6) (4,7) (8,1) (7,2); the query (9,2) is point 1000
  (func $init_wiki (local $i i32)
    (call $setc (i32.const 0) (i32.const 0) (f64.const 2)) (call $setc (i32.const 0) (i32.const 1) (f64.const 3))
    (call $setc (i32.const 1) (i32.const 0) (f64.const 5)) (call $setc (i32.const 1) (i32.const 1) (f64.const 4))
    (call $setc (i32.const 2) (i32.const 0) (f64.const 9)) (call $setc (i32.const 2) (i32.const 1) (f64.const 6))
    (call $setc (i32.const 3) (i32.const 0) (f64.const 4)) (call $setc (i32.const 3) (i32.const 1) (f64.const 7))
    (call $setc (i32.const 4) (i32.const 0) (f64.const 8)) (call $setc (i32.const 4) (i32.const 1) (f64.const 1))
    (call $setc (i32.const 5) (i32.const 0) (f64.const 7)) (call $setc (i32.const 5) (i32.const 1) (f64.const 2))
    (call $setc (i32.const 1000) (i32.const 0) (f64.const 9)) (call $setc (i32.const 1000) (i32.const 1) (f64.const 2))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 6)))
        (call $seti (global.get $IDX) (local.get $i) (local.get $i))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $init_random (local $i i32) (local $k i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 1000)))
        (local.set $k (i32.const 0))
        (block $kdone
          (loop $knext
            (br_if $kdone (i32.ge_u (local.get $k) (i32.const 3)))
            (call $setc (local.get $i) (local.get $k) (call $rand))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $knext)))
        (call $seti (global.get $IDX) (local.get $i) (local.get $i))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.set $k (i32.const 0))
    (block $qdone
      (loop $qnext
        (br_if $qdone (i32.ge_u (local.get $k) (i32.const 3)))
        (call $setc (i32.const 1000) (local.get $k) (call $rand))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $qnext))))

  (func $_start
    (global.set $dims (i32.const 2))
    (call $init_wiki)
    (call $show (i32.const 1024) (i32.const 24) (call $build (i32.const 0) (i32.const 6) (i32.const 0)))
    (global.set $dims (i32.const 3))
    (call $init_random)
    (call $show (i32.const 1056) (i32.const 37) (call $build (i32.const 0) (i32.const 1000) (i32.const 0)))
    (call $flush))
  (export "_start" (func $_start)))
