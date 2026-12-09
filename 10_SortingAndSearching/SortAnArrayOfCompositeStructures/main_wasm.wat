;; Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
;; Transliterated from main_rs.rs (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. fixed data
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  ;; records: 24-byte slots = 8-byte NUL-padded name + 16-byte NUL-padded category, at 1024
  ;; index permutation (i32 x 6) at 2048
  (data (i32.const 1024)
    ;; David, Manager
    "\44\61\76\69\64\00\00\00\4d\61\6e\61\67\65\72\00\00\00\00\00\00\00\00\00"
    ;; Alice, Sales
    "\41\6c\69\63\65\00\00\00\53\61\6c\65\73\00\00\00\00\00\00\00\00\00\00\00"
    ;; Joanna, Director
    "\4a\6f\61\6e\6e\61\00\00\44\69\72\65\63\74\6f\72\00\00\00\00\00\00\00\00"
    ;; Henry, Admin
    "\48\65\6e\72\79\00\00\00\41\64\6d\69\6e\00\00\00\00\00\00\00\00\00\00\00"
    ;; Tim, Sales
    "\54\69\6d\00\00\00\00\00\53\61\6c\65\73\00\00\00\00\00\00\00\00\00\00\00"
    ;; Juan, Admin
    "\4a\75\61\6e\00\00\00\00\41\64\6d\69\6e\00\00\00\00\00\00\00\00\00\00\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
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

  ;; print a NUL-terminated string
  (func $put_str (param $s i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $s))))
        (call $putc (i32.load8_u (local.get $s)))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $next))))

  ;; 1 if the two NUL-terminated strings are equal
  (func $streq (param $a i32) (param $b i32) (result i32)
    (block $ne
      (loop $next
        (br_if $ne (i32.ne (i32.load8_u (local.get $a)) (i32.load8_u (local.get $b))))
        (if (i32.eqz (i32.load8_u (local.get $a))) (then (return (i32.const 1))))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (local.set $b (i32.add (local.get $b) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; print a non-negative f64 with up to 2 decimals, trailing zeros trimmed
  (func $put_f64 (param $v f64) (local $n i32)
    (local.set $n (i32.trunc_f64_s (f64.nearest (f64.mul (local.get $v) (f64.const 100)))))
    (call $put_int (i32.div_u (local.get $n) (i32.const 100)))
    (if (i32.rem_u (local.get $n) (i32.const 100))
      (then
        (call $putc (i32.const 46)) ;; '.'
        (call $putc (i32.add (i32.const 48) (i32.div_u (i32.rem_u (local.get $n) (i32.const 100)) (i32.const 10))))
        (if (i32.rem_u (local.get $n) (i32.const 10))
          (then (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $rec (param $k i32) (result i32)  ;; address of the record at sorted position $k
    (i32.add (i32.const 1024)
      (i32.mul (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $k) (i32.const 2)))) (i32.const 24))))

  ;; 1 if string a sorts strictly before string b (bytewise)
  (func $less (param $a i32) (param $b i32) (result i32)
    (loop $next
      (if (i32.lt_u (i32.load8_u (local.get $a)) (i32.load8_u (local.get $b))) (then (return (i32.const 1))))
      (if (i32.gt_u (i32.load8_u (local.get $a)) (i32.load8_u (local.get $b))) (then (return (i32.const 0))))
      (if (i32.eqz (i32.load8_u (local.get $a))) (then (return (i32.const 0))))
      (local.set $a (i32.add (local.get $a) (i32.const 1)))
      (local.set $b (i32.add (local.get $b) (i32.const 1)))
      (br $next))
    (i32.const 0))

  (func (export "_start") (local $i i32) (local $j i32) (local $key i32) (local $len i32) (local $r i32)
    (block $d0 (loop $l0
      (br_if $d0 (i32.ge_s (local.get $i) (i32.const 6)))
      (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2))) (local.get $i))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l0)))
    ;; insertion sort of the permutation by name
    (local.set $i (i32.const 1))
    (block $d1 (loop $l1
      (br_if $d1 (i32.ge_s (local.get $i) (i32.const 6)))
      (local.set $key (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))))
      (local.set $j (i32.sub (local.get $i) (i32.const 1)))
      (block $d2 (loop $l2
        (br_if $d2 (i32.lt_s (local.get $j) (i32.const 0)))
        (br_if $d2 (i32.eqz (call $less (i32.add (i32.const 1024) (i32.mul (local.get $key) (i32.const 24)))
                                        (call $rec (local.get $j)))))
        (i32.store (i32.add (i32.const 2048) (i32.shl (i32.add (local.get $j) (i32.const 1)) (i32.const 2)))
                   (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $j) (i32.const 2)))))
        (local.set $j (i32.sub (local.get $j) (i32.const 1)))
        (br $l2)))
      (i32.store (i32.add (i32.const 2048) (i32.shl (i32.add (local.get $j) (i32.const 1)) (i32.const 2))) (local.get $key))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l1)))
    ;; print "name   : category"
    (local.set $i (i32.const 0))
    (block $d3 (loop $l3
      (br_if $d3 (i32.ge_s (local.get $i) (i32.const 6)))
      (local.set $r (call $rec (local.get $i)))
      (call $put_str (local.get $r))
      ;; pad the name to 6 columns
      (local.set $len (i32.const 0))
      (block $dl (loop $ll
        (br_if $dl (i32.eqz (i32.load8_u (i32.add (local.get $r) (local.get $len)))))
        (local.set $len (i32.add (local.get $len) (i32.const 1)))
        (br $ll)))
      (block $dp (loop $lp
        (br_if $dp (i32.ge_s (local.get $len) (i32.const 6)))
        (call $putc (i32.const 32))
        (local.set $len (i32.add (local.get $len) (i32.const 1)))
        (br $lp)))
      (call $putc (i32.const 32)) (call $putc (i32.const 58)) (call $putc (i32.const 32))
      (call $put_str (i32.add (local.get $r) (i32.const 8)))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l3)))
    (call $flush)))
