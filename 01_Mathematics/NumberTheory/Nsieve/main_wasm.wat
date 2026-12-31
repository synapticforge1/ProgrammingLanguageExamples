;; Original benchmark from this collection (not a Rosetta Code task): Nsieve
;; Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
;; WASI preview 1. The command-line argument is not read: n is fixed at the default 4.
(module
  (import "wasi_snapshot_preview1" "fd_write" (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 4)
  ;; 0..15 iovec; 64..127 output line; 1024.. flags (one byte per number, up to 160000)
  (data (i32.const 64) "Primes up to ")
  (global $pos (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 64) (global.get $pos)) (local.get $c))
    (global.set $pos (i32.add (global.get $pos) (i32.const 1))))

  ;; print v right-aligned in 8 columns
  (func $put8 (param $v i32)
    (local $digits i32) (local $t i32) (local $k i32)
    (local.set $t (local.get $v))
    (local.set $digits (i32.const 0))
    (loop $cnt
      (local.set $digits (i32.add (local.get $digits) (i32.const 1)))
      (local.set $t (i32.div_u (local.get $t) (i32.const 10)))
      (br_if $cnt (local.get $t)))
    (local.set $k (i32.sub (i32.const 8) (local.get $digits)))
    (block $done
      (loop $sp
        (br_if $done (i32.le_s (local.get $k) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))
        (br $sp)))
    ;; digits written backwards into place
    (local.set $k (i32.add (global.get $pos) (local.get $digits)))
    (global.set $pos (local.get $k))
    (local.set $t (local.get $v))
    (loop $wr
      (local.set $k (i32.sub (local.get $k) (i32.const 1)))
      (i32.store8 (i32.add (i32.const 64) (local.get $k))
        (i32.add (i32.const 48) (i32.rem_u (local.get $t) (i32.const 10))))
      (local.set $t (i32.div_u (local.get $t) (i32.const 10)))
      (br_if $wr (local.get $t))))

  (func $nsieve (param $n i32)
    (local $i i32) (local $j i32) (local $count i32)
    ;; clear flags
    (local.set $i (i32.const 0))
    (block $cd
      (loop $cl
        (br_if $cd (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store8 (i32.add (i32.const 1024) (local.get $i)) (i32.const 0))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $cl)))
    (local.set $i (i32.const 2))
    (block $od
      (loop $ol
        (br_if $od (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.eqz (i32.load8_u (i32.add (i32.const 1024) (local.get $i))))
          (then
            (local.set $count (i32.add (local.get $count) (i32.const 1)))
            (local.set $j (i32.shl (local.get $i) (i32.const 1)))
            (block $id
              (loop $il
                (br_if $id (i32.ge_u (local.get $j) (local.get $n)))
                (i32.store8 (i32.add (i32.const 1024) (local.get $j)) (i32.const 1))
                (local.set $j (i32.add (local.get $j) (local.get $i)))
                (br $il)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $ol)))
    ;; line: "Primes up to " (13 bytes already at 64), n, space, count, newline
    (global.set $pos (i32.const 13))
    (call $put8 (local.get $n))
    (call $putc (i32.const 32))
    (call $put8 (local.get $count))
    (call $putc (i32.const 10))
    (i32.store (i32.const 0) (i32.const 64))
    (i32.store (i32.const 4) (global.get $pos))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func (export "_start")
    (local $i i32)
    (loop $l
      (call $nsieve (i32.shl (i32.const 10000) (i32.sub (i32.const 4) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 3)))))
)
