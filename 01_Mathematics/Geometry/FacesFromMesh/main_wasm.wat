;; Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
;; Transliterated from main_ts.ts (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   perimeters Q (3), R (3), U (7), V (7) as i32
  ;;   1200..   edge lists E, F, G, H as i32 pairs; 1400 holds (address, edge count) for each face
  ;;   2048..   sorted copy of the edges being walked   2200..  the perimeter found (i32)
  ;;   2300..   reversed copy for the reflection test   2400..  sorted copy for printing
  ;;   3000..   text   4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $pn (mut i32) (i32.const 0))

  ;; 8 1 3 | 1 3 8 | 18 8 14 10 12 17 19 | 8 14 10 12 17 19 18
  (data (i32.const 1024) "\08\00\00\00\01\00\00\00\03\00\00\00")
  (data (i32.const 1040) "\01\00\00\00\03\00\00\00\08\00\00\00")
  (data (i32.const 1056) "\12\00\00\00\08\00\00\00\0e\00\00\00\0a\00\00\00\0c\00\00\00\11\00\00\00\13\00\00\00")
  (data (i32.const 1088) "\08\00\00\00\0e\00\00\00\0a\00\00\00\0c\00\00\00\11\00\00\00\13\00\00\00\12\00\00\00")
  ;; E: (1,11) (7,11) (1,7)   F: (11,23) (1,17) (17,23) (1,11)
  ;; G: (8,14) (17,19) (10,12) (10,14) (12,17) (8,18) (18,19)   H: (1,3) (9,11) (3,11) (1,11)
  (data (i32.const 1200) "\01\00\00\00\0b\00\00\00\07\00\00\00\0b\00\00\00\01\00\00\00\07\00\00\00")
  (data (i32.const 1232) "\0b\00\00\00\17\00\00\00\01\00\00\00\11\00\00\00\11\00\00\00\17\00\00\00\01\00\00\00\0b\00\00\00")
  (data (i32.const 1280) "\08\00\00\00\0e\00\00\00\11\00\00\00\13\00\00\00\0a\00\00\00\0c\00\00\00\0a\00\00\00\0e\00\00\00\0c\00\00\00\11\00\00\00\08\00\00\00\12\00\00\00\12\00\00\00\13\00\00\00")
  (data (i32.const 1344) "\01\00\00\00\03\00\00\00\09\00\00\00\0b\00\00\00\03\00\00\00\0b\00\00\00\01\00\00\00\0b\00\00\00")
  ;; (address, edge count) for E, F, G, H: 1200 3, 1232 4, 1280 7, 1344 4
  (data (i32.const 1400) "\b0\04\00\00\03\00\00\00\d0\04\00\00\04\00\00\00\00\05\00\00\07\00\00\00\40\05\00\00\04\00\00\00")
  (data (i32.const 3000) "Perimeter format equality checks:\n")
  (data (i32.const 3040) "  Q ")
  (data (i32.const 3048) " R\n")
  (data (i32.const 3056) "  U ")
  (data (i32.const 3064) " V\n")
  (data (i32.const 3072) "==")
  (data (i32.const 3076) "!=")
  (data (i32.const 3080) "\nEdge to perimeter format translations:\n")
  (data (i32.const 3128) "}\n     -> ")
  (data (i32.const 3144) ">>>Error! Invalid edge format<<<\n")
  (data (i32.const 3200) "EFGH")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- perimeter equality ----
  ;; 1 when b is a rotation of a (both n values)
  (func $rotation_equal (param $a i32) (param $b i32) (param $n i32) (result i32)
    (local $r i32) (local $i i32) (local $ok i32)
    (block $done_r
      (loop $next_r
        (br_if $done_r (i32.ge_u (local.get $r) (local.get $n)))
        (local.set $ok (i32.const 1))
        (local.set $i (i32.const 0))
        (block $done_i
          (loop $next_i
            (br_if $done_i (i32.ge_u (local.get $i) (local.get $n)))
            (if (i32.ne
                  (i32.load (i32.add (local.get $a)
                    (i32.shl (i32.rem_u (i32.add (local.get $r) (local.get $i)) (local.get $n)) (i32.const 2))))
                  (i32.load (i32.add (local.get $b) (i32.shl (local.get $i) (i32.const 2)))))
              (then (local.set $ok (i32.const 0)) (br $done_i)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $next_i)))
        (if (local.get $ok) (then (return (i32.const 1))))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $next_r)))
    (i32.const 0))

  (func $contains (param $a i32) (param $n i32) (param $x i32) (result i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.eq (i32.load (i32.add (local.get $a) (i32.shl (local.get $i) (i32.const 2)))) (local.get $x))
          (then (return (i32.const 1))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; same set, same length, and a rotation or reflection of one is the other
  (func $perim_equal (param $p1 i32) (param $p2 i32) (param $n i32) (result i32)
    (local $i i32)
    (block $d1
      (loop $l1
        (br_if $d1 (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.eqz (call $contains (local.get $p2) (local.get $n)
              (i32.load (i32.add (local.get $p1) (i32.shl (local.get $i) (i32.const 2))))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l1)))
    (local.set $i (i32.const 0))
    (block $d2
      (loop $l2
        (br_if $d2 (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.eqz (call $contains (local.get $p1) (local.get $n)
              (i32.load (i32.add (local.get $p2) (i32.shl (local.get $i) (i32.const 2))))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l2)))
    (if (call $rotation_equal (local.get $p1) (local.get $p2) (local.get $n))
      (then (return (i32.const 1))))
    ;; p2 reversed into 2300
    (local.set $i (i32.const 0))
    (block $d3
      (loop $l3
        (br_if $d3 (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store (i32.add (i32.const 2300) (i32.shl (local.get $i) (i32.const 2)))
          (i32.load (i32.add (local.get $p2)
            (i32.shl (i32.sub (i32.sub (local.get $n) (i32.const 1)) (local.get $i)) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l3)))
    (call $rotation_equal (local.get $p1) (i32.const 2300) (local.get $n)))

  ;; ---- edge to perimeter format ----
  ;; insertion sort of n (a, b) pairs at p, ascending
  (func $sort_edges (param $p i32) (param $n i32)
    (local $i i32) (local $j i32) (local $xa i32) (local $xb i32) (local $ja i32) (local $jb i32)
    (local.set $i (i32.const 1))
    (block $done
      (loop $outer
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $xa (i32.load (i32.add (local.get $p) (i32.shl (local.get $i) (i32.const 3)))))
        (local.set $xb (i32.load (i32.add (local.get $p) (i32.add (i32.shl (local.get $i) (i32.const 3)) (i32.const 4)))))
        (local.set $j (local.get $i))
        (block $placed
          (loop $inner
            (br_if $placed (i32.eqz (local.get $j)))
            (local.set $ja (i32.load (i32.add (local.get $p) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 3)))))
            (local.set $jb (i32.load (i32.add (local.get $p)
              (i32.add (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 3)) (i32.const 4)))))
            (br_if $placed (i32.eqz (i32.or
              (i32.lt_s (local.get $xa) (local.get $ja))
              (i32.and (i32.eq (local.get $xa) (local.get $ja)) (i32.lt_s (local.get $xb) (local.get $jb))))))
            (i32.store (i32.add (local.get $p) (i32.shl (local.get $j) (i32.const 3))) (local.get $ja))
            (i32.store (i32.add (local.get $p) (i32.add (i32.shl (local.get $j) (i32.const 3)) (i32.const 4))) (local.get $jb))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $inner)))
        (i32.store (i32.add (local.get $p) (i32.shl (local.get $j) (i32.const 3))) (local.get $xa))
        (i32.store (i32.add (local.get $p) (i32.add (i32.shl (local.get $j) (i32.const 3)) (i32.const 4))) (local.get $xb))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer))))

  ;; walks the n edges at src; the perimeter goes to 2200 with its length in $pn; 0 for an invalid edge format
  (func $edge_to_periphery (param $src i32) (param $n i32) (result i32)
    (local $k i32) (local $m i32) (local $left i32) (local $last i32) (local $found i32)
    (local $addr i32) (local $i i32) (local $j i32) (local $next i32)
    (block $copied
      (loop $copy
        (br_if $copied (i32.ge_u (local.get $k) (i32.shl (local.get $n) (i32.const 1))))
        (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $k) (i32.const 2)))
          (i32.load (i32.add (local.get $src) (i32.shl (local.get $k) (i32.const 2)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $copy)))
    (call $sort_edges (i32.const 2048) (local.get $n))
    (i32.store (i32.const 2200) (i32.load (i32.const 2048)))
    (i32.store (i32.const 2204) (i32.load (i32.const 2052)))
    (global.set $pn (i32.const 2))
    (local.set $last (i32.load (i32.const 2052)))
    (local.set $left (i32.sub (local.get $n) (i32.const 1)))
    (block $finished
      (loop $walk
        (br_if $finished (i32.eqz (local.get $left)))
        (local.set $found (i32.const 0))
        (local.set $k (i32.const 0))
        (block $scanned
          (loop $scan
            (br_if $scanned (i32.ge_u (local.get $k) (local.get $left)))
            ;; the edge at index 1 + k
            (local.set $addr (i32.add (i32.const 2048) (i32.shl (i32.add (local.get $k) (i32.const 1)) (i32.const 3))))
            (local.set $i (i32.load (local.get $addr)))
            (local.set $j (i32.load (i32.add (local.get $addr) (i32.const 4))))
            (block $skip
              (if (i32.eq (local.get $i) (local.get $last))
                (then (local.set $next (local.get $j)))
                (else
                  (if (i32.eq (local.get $j) (local.get $last))
                    (then (local.set $next (local.get $i)))
                    (else (br $skip)))))
              (i32.store (i32.add (i32.const 2200) (i32.shl (global.get $pn) (i32.const 2))) (local.get $next))
              (global.set $pn (i32.add (global.get $pn) (i32.const 1)))
              (local.set $last (local.get $next))
              ;; remove the edge: shift the later ones down
              (local.set $m (local.get $k))
              (block $shifted
                (loop $shift
                  (br_if $shifted (i32.ge_u (i32.add (local.get $m) (i32.const 1)) (local.get $left)))
                  (local.set $addr (i32.add (i32.const 2048) (i32.shl (i32.add (local.get $m) (i32.const 1)) (i32.const 3))))
                  (i32.store (local.get $addr) (i32.load (i32.add (local.get $addr) (i32.const 8))))
                  (i32.store (i32.add (local.get $addr) (i32.const 4)) (i32.load (i32.add (local.get $addr) (i32.const 12))))
                  (local.set $m (i32.add (local.get $m) (i32.const 1)))
                  (br $shift)))
              (local.set $left (i32.sub (local.get $left) (i32.const 1)))
              (local.set $found (i32.const 1))
              (br $scanned))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $scan)))
        (if (i32.eqz (local.get $found)) (then (return (i32.const 0))))
        (br $walk)))
    (global.set $pn (i32.sub (global.get $pn) (i32.const 1)))
    (i32.const 1))

  ;; ---- printing ----
  (func $show_edges (param $src i32) (param $n i32)
    (local $k i32) (local $addr i32)
    (block $copied
      (loop $copy
        (br_if $copied (i32.ge_u (local.get $k) (i32.shl (local.get $n) (i32.const 1))))
        (i32.store (i32.add (i32.const 2400) (i32.shl (local.get $k) (i32.const 2)))
          (i32.load (i32.add (local.get $src) (i32.shl (local.get $k) (i32.const 2)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $copy)))
    (call $sort_edges (i32.const 2400) (local.get $n))
    (call $putc (i32.const 123)) ;; '{'
    (local.set $k (i32.const 0))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $n)))
        (if (local.get $k)
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (local.set $addr (i32.add (i32.const 2400) (i32.shl (local.get $k) (i32.const 3))))
        (call $putc (i32.const 40)) ;; '('
        (call $put_int (i32.load (local.get $addr)))
        (call $putc (i32.const 44)) (call $putc (i32.const 32))
        (call $put_int (i32.load (i32.add (local.get $addr) (i32.const 4))))
        (call $putc (i32.const 41)) ;; ')'
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next))))

  (func $show_perimeter
    (local $k i32)
    (call $putc (i32.const 91)) ;; '['
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (global.get $pn)))
        (if (local.get $k)
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (call $put_int (i32.load (i32.add (i32.const 2200) (i32.shl (local.get $k) (i32.const 2)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93))) ;; ']'

  (func $put_op (param $equal i32)
    (if (local.get $equal)
      (then (call $put_str (i32.const 3072) (i32.const 2)))
      (else (call $put_str (i32.const 3076) (i32.const 2)))))

  (func $main (export "_start")
    (local $k i32) (local $addr i32) (local $n i32)
    (call $put_str (i32.const 3000) (i32.const 34))
    (call $put_str (i32.const 3040) (i32.const 4))
    (call $put_op (call $perim_equal (i32.const 1024) (i32.const 1040) (i32.const 3)))
    (call $put_str (i32.const 3048) (i32.const 3))
    (call $put_str (i32.const 3056) (i32.const 4))
    (call $put_op (call $perim_equal (i32.const 1056) (i32.const 1088) (i32.const 7)))
    (call $put_str (i32.const 3064) (i32.const 3))
    (call $put_str (i32.const 3080) (i32.const 40))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (i32.const 4)))
        (local.set $addr (i32.load (i32.add (i32.const 1400) (i32.shl (local.get $k) (i32.const 3)))))
        (local.set $n (i32.load (i32.add (i32.const 1404) (i32.shl (local.get $k) (i32.const 3)))))
        (call $putc (i32.const 32)) (call $putc (i32.const 32))
        (call $putc (i32.load8_u (i32.add (i32.const 3200) (local.get $k))))
        (call $putc (i32.const 58)) (call $putc (i32.const 32)) ;; ": "
        (call $show_edges (local.get $addr) (local.get $n))
        (call $put_str (i32.const 3128) (i32.const 10)) ;; "}" newline and the arrow
        (if (call $edge_to_periphery (local.get $addr) (local.get $n))
          (then (call $show_perimeter) (call $putc (i32.const 10)))
          (else (call $put_str (i32.const 3144) (i32.const 33))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (call $flush))
)
