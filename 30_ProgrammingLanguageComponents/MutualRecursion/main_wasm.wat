;; Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; 0..3 iovec, 8..11 nwritten, 16.. output buffer
  (global $len (mut i32) (i32.const 0))

  ;; F(0)=1, F(n)=n-M(F(n-1))
  (func $F (param $n i32) (result i32)
    (if (result i32) (i32.eqz (local.get $n))
      (then (i32.const 1))
      (else (i32.sub (local.get $n)
              (call $M (call $F (i32.sub (local.get $n) (i32.const 1))))))))

  ;; M(0)=0, M(n)=n-F(M(n-1))
  (func $M (param $n i32) (result i32)
    (if (result i32) (i32.eqz (local.get $n))
      (then (i32.const 0))
      (else (i32.sub (local.get $n)
              (call $F (call $M (i32.sub (local.get $n) (i32.const 1))))))))

  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 16) (global.get $len)) (local.get $c))
    (global.set $len (i32.add (global.get $len) (i32.const 1))))

  ;; prints a non-negative int below 100
  (func $put_int (param $v i32)
    (if (i32.ge_u (local.get $v) (i32.const 10))
      (then (call $putc (i32.add (i32.const 48) (i32.div_u (local.get $v) (i32.const 10))))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 16))
    (i32.store (i32.const 4) (global.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $len (i32.const 0)))

  (func $show (param $which i32)
    (local $i i32)
    (call $putc (i32.const 91))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 20)))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (if (local.get $which)
          (then (call $put_int (call $M (local.get $i))))
          (else (call $put_int (call $F (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $show (i32.const 0))
    (call $show (i32.const 1))
    (call $flush))
)
