;; Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Python's pprint (width 9) is reproduced by $format; it writes the one-line text, measures it and rewinds the
;; output buffer when the text is too wide, then writes the wrapped form with the extra four spaces of the indent.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the six input lists, 1200.. strings
  ;;   4096..16383  output buffer (flushed once at the end)    16384..  node heap (bump allocated)
  ;; A node is 20 bytes: type (0 value, 1 list), value, first child, last child, next sibling.
  (global $out (mut i32) (i32.const 4096))
  (global $heap (mut i32) (i32.const 16384))
  (global $idx (mut i32) (i32.const 0))

  ;; the inputs as little-endian i32 values: [1,2,4] [3,1,3,1] [1,2,3,1] [3,2,1,3] [3,3,3,1,1,3,3,3]
  (data (i32.const 1024) "\01\00\00\00\02\00\00\00\04\00\00\00")
  (data (i32.const 1040) "\03\00\00\00\01\00\00\00\03\00\00\00\01\00\00\00")
  (data (i32.const 1056) "\01\00\00\00\02\00\00\00\03\00\00\00\01\00\00\00")
  (data (i32.const 1072) "\03\00\00\00\02\00\00\00\01\00\00\00\03\00\00\00")
  (data (i32.const 1088) "\03\00\00\00\03\00\00\00\03\00\00\00\01\00\00\00\01\00\00\00\03\00\00\00\03\00\00\00\03\00\00\00")
  (data (i32.const 1200) " NESTS TO: ")
  (data (i32.const 1216) " OR ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $spaces (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $n) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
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

  ;; ---- nodes ----
  (func $new (param $type i32) (param $val i32) (result i32) (local $p i32)
    (local.set $p (global.get $heap))
    (global.set $heap (i32.add (local.get $p) (i32.const 20)))
    (i32.store (local.get $p) (local.get $type))
    (i32.store (i32.add (local.get $p) (i32.const 4)) (local.get $val))
    (local.get $p))

  ;; append child to the list parent
  (func $add (param $parent i32) (param $child i32)
    (if (i32.eqz (i32.load (i32.add (local.get $parent) (i32.const 8))))
      (then (i32.store (i32.add (local.get $parent) (i32.const 8)) (local.get $child)))
      (else (i32.store
              (i32.add (i32.load (i32.add (local.get $parent) (i32.const 12))) (i32.const 16))
              (local.get $child))))
    (i32.store (i32.add (local.get $parent) (i32.const 12)) (local.get $child)))

  ;; Python's to_tree: returns the list built; the index reached is left in $idx.
  (func $to_tree (param $x i32) (param $len i32) (param $start i32) (param $depth i32) (result i32)
    (local $index i32) (local $so i32) (local $t i32) (local $deeper i32)
    (local.set $index (local.get $start))
    (local.set $so (call $new (i32.const 1) (i32.const 0)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $index) (local.get $len)))
        (local.set $t (i32.load (i32.add (local.get $x) (i32.shl (local.get $index) (i32.const 2)))))
        (if (i32.eq (local.get $t) (local.get $depth))
          (then (call $add (local.get $so) (call $new (i32.const 0) (local.get $t))))
          (else
            (if (i32.gt_s (local.get $t) (local.get $depth))
              (then
                (local.set $deeper
                  (call $to_tree (local.get $x) (local.get $len) (local.get $index)
                                 (i32.add (local.get $depth) (i32.const 1))))
                (local.set $index (global.get $idx))
                (call $add (local.get $so) (local.get $deeper)))
              (else
                (local.set $index (i32.sub (local.get $index) (i32.const 1)))
                (br $done)))))
        (local.set $index (i32.add (local.get $index) (i32.const 1)))
        (br $next)))
    (global.set $idx (local.get $index))
    (local.get $so))

  ;; the one-line text of a node, as Python prints it
  (func $repr (param $n i32) (local $c i32) (local $first i32)
    (if (i32.eqz (i32.load (local.get $n)))
      (then (call $put_int (i32.load (i32.add (local.get $n) (i32.const 4)))))
      (else
        (call $putc (i32.const 91)) ;; '['
        (local.set $first (i32.load (i32.add (local.get $n) (i32.const 8))))
        (local.set $c (local.get $first))
        (block $end
          (loop $next
            (br_if $end (i32.eqz (local.get $c)))
            (if (i32.ne (local.get $c) (local.get $first))
              (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
            (call $repr (local.get $c))
            (local.set $c (i32.load (i32.add (local.get $c) (i32.const 16))))
            (br $next)))
        (call $putc (i32.const 93)))))

  ;; pprint's _format with width 9 (every line break is followed by the four extra spaces)
  (func $format (param $n i32) (param $indent i32) (param $allow i32)
    (local $saved i32) (local $len i32) (local $c i32) (local $first i32) (local $a i32)
    (local.set $saved (global.get $out))
    (call $repr (local.get $n))
    (local.set $len (i32.sub (global.get $out) (local.get $saved)))
    (local.set $first (i32.load (i32.add (local.get $n) (i32.const 8))))
    (if (i32.or
          (i32.or (i32.eqz (i32.load (local.get $n))) (i32.eqz (local.get $first)))
          (i32.le_s (local.get $len)
                    (i32.sub (i32.sub (i32.const 9) (local.get $indent)) (local.get $allow))))
      (then (return)))
    (global.set $out (local.get $saved))
    (call $putc (i32.const 91))
    (local.set $c (local.get $first))
    (block $end
      (loop $next
        (br_if $end (i32.eqz (local.get $c)))
        (if (i32.ne (local.get $c) (local.get $first))
          (then
            (call $putc (i32.const 44))
            (call $putc (i32.const 10))
            (call $spaces (i32.add (i32.const 4) (i32.add (local.get $indent) (i32.const 1))))))
        (local.set $a (i32.const 1))
        (if (i32.eqz (i32.load (i32.add (local.get $c) (i32.const 16))))
          (then (local.set $a (i32.add (local.get $allow) (i32.const 1)))))
        (call $format (local.get $c) (i32.add (local.get $indent) (i32.const 1)) (local.get $a))
        (local.set $c (i32.load (i32.add (local.get $c) (i32.const 16))))
        (br $next)))
    (call $putc (i32.const 93)))

  ;; build the tree of the list at $p ($len values) and print the two lines
  (func $show (param $p i32) (param $len i32) (local $flat i32) (local $nest i32) (local $i i32)
    (local.set $flat (call $new (i32.const 1) (i32.const 0)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $len)))
        (call $add (local.get $flat)
          (call $new (i32.const 0)
            (i32.load (i32.add (local.get $p) (i32.shl (local.get $i) (i32.const 2))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.set $nest (call $to_tree (local.get $p) (local.get $len) (i32.const 0) (i32.const 1)))
    (call $repr (local.get $flat))
    (call $put_str (i32.const 1200) (i32.const 11))
    (call $repr (local.get $nest))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 1216) (i32.const 4))
    (call $format (local.get $nest) (i32.const 0) (i32.const 0))
    (call $putc (i32.const 10))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $show (i32.const 1024) (i32.const 0))
    (call $show (i32.const 1024) (i32.const 3))
    (call $show (i32.const 1040) (i32.const 4))
    (call $show (i32.const 1056) (i32.const 4))
    (call $show (i32.const 1072) (i32.const 4))
    (call $show (i32.const 1088) (i32.const 8))
    (call $flush)))
