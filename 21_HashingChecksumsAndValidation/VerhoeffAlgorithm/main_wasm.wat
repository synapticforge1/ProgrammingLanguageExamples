;; Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   100      multiplication table d (10x10 bytes)      200  inverse table (10 bytes)
  ;;   210      permutation table p (8x10 bytes)          300.. text fragments   600.. test numbers
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 100)
    "\00\01\02\03\04\05\06\07\08\09"
    "\01\02\03\04\00\06\07\08\09\05"
    "\02\03\04\00\01\07\08\09\05\06"
    "\03\04\00\01\02\08\09\05\06\07"
    "\04\00\01\02\03\09\05\06\07\08"
    "\05\09\08\07\06\00\04\03\02\01"
    "\06\05\09\08\07\01\00\04\03\02"
    "\07\06\05\09\08\02\01\00\04\03"
    "\08\07\06\05\09\03\02\01\00\04"
    "\09\08\07\06\05\04\03\02\01\00")
  (data (i32.const 200) "\00\04\03\02\01\05\06\07\08\09")
  (data (i32.const 210)
    "\00\01\02\03\04\05\06\07\08\09"
    "\01\05\07\06\02\08\03\00\09\04"
    "\05\08\00\03\07\09\06\01\04\02"
    "\08\09\01\06\00\04\03\05\02\07"
    "\09\04\05\03\01\02\06\08\07\00"
    "\04\02\08\06\05\07\03\09\00\01"
    "\02\07\09\03\08\00\06\04\01\05"
    "\07\00\04\06\09\01\03\02\05\08")

  ;; text fragments
  (data (i32.const 300) "Validation")                                  ;; 300, 10
  (data (i32.const 310) "Check digit")                                 ;; 310, 11
  (data (i32.const 321) " calculations for ")                          ;; 321, 18
  (data (i32.const 340) ":\0a\0a i  ni  p[i,ni]   c\0a------------------\0a") ;; 340, 42
  (data (i32.const 384) "inv(")                                        ;; 384, 4
  (data (i32.const 388) ") = ")                                        ;; 388, 4
  (data (i32.const 400) "The check digit for '")                       ;; 400, 21
  (data (i32.const 424) "The validation for '")                        ;; 424, 20
  (data (i32.const 448) "' is ")                                       ;; 448, 5
  (data (i32.const 456) "correct")                                     ;; 456, 7
  (data (i32.const 464) "incorrect")                                   ;; 464, 9

  ;; test numbers (digit strings)
  (data (i32.const 600) "236")            ;; 600, 3
  (data (i32.const 604) "2363")           ;; 604, 4
  (data (i32.const 609) "2369")           ;; 609, 4
  (data (i32.const 614) "12345")          ;; 614, 5
  (data (i32.const 620) "123451")         ;; 620, 6
  (data (i32.const 627) "123459")         ;; 627, 6
  (data (i32.const 634) "123456789012")   ;; 634, 12
  (data (i32.const 647) "1234567890120")  ;; 647, 13
  (data (i32.const 661) "1234567890129")  ;; 661, 13

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $ptr i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $spaces (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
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

  ;; right-aligned in width 2
  (func $put_int2 (param $v i32)
    (if (i32.lt_u (local.get $v) (i32.const 10))
      (then (call $putc (i32.const 32))))
    (call $put_int (local.get $v)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the algorithm ----
  ;; Verhoeff checksum over the digit string at $ptr ($len digits).
  ;; Validation mode: result is 1 when the last digit is a correct check digit, else 0.
  ;; Check digit mode: a 0 is appended and the result is the check digit.
  ;; Prints the digit by digit table when $verbose, then the conclusion line (terse = false).
  (func $run (param $ptr i32) (param $len i32) (param $validate i32) (param $verbose i32)
    (local $total i32) (local $i i32) (local $idx i32) (local $ni i32) (local $p i32) (local $c i32) (local $res i32)
    (if (local.get $verbose)
      (then
        (call $putc (i32.const 10))
        (if (local.get $validate)
          (then (call $put_str (i32.const 300) (i32.const 10)))
          (else (call $put_str (i32.const 310) (i32.const 11))))
        (call $put_str (i32.const 321) (i32.const 18))
        (call $put_str (local.get $ptr) (local.get $len))
        (call $put_str (i32.const 340) (i32.const 42))))
    (local.set $total (local.get $len))
    (if (i32.eqz (local.get $validate))
      (then (local.set $total (i32.add (local.get $total) (i32.const 1)))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $total)))
        (local.set $idx (i32.sub (i32.sub (local.get $total) (i32.const 1)) (local.get $i)))
        ;; the appended 0 (check digit mode) sits at index $len
        (local.set $ni (i32.const 0))
        (if (i32.lt_u (local.get $idx) (local.get $len))
          (then (local.set $ni
            (i32.sub (i32.load8_u (i32.add (local.get $ptr) (local.get $idx))) (i32.const 48)))))
        (local.set $p (i32.load8_u
          (i32.add (i32.const 210)
            (i32.add (i32.mul (i32.rem_u (local.get $i) (i32.const 8)) (i32.const 10)) (local.get $ni)))))
        (local.set $c (i32.load8_u
          (i32.add (i32.const 100)
            (i32.add (i32.mul (local.get $c) (i32.const 10)) (local.get $p)))))
        (if (local.get $verbose)
          (then
            (call $put_int2 (local.get $i))
            (call $spaces (i32.const 2))
            (call $put_int (local.get $ni))
            (call $spaces (i32.const 6))
            (call $put_int (local.get $p))
            (call $spaces (i32.const 4))
            (call $put_int (local.get $c))
            (call $putc (i32.const 10))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.set $res (i32.load8_u (i32.add (i32.const 200) (local.get $c))))
    (if (local.get $validate)
      (then (local.set $res (i32.eqz (local.get $c)))))
    (if (i32.and (local.get $verbose) (i32.eqz (local.get $validate)))
      (then
        (call $putc (i32.const 10))
        (call $put_str (i32.const 384) (i32.const 4))
        (call $put_int (local.get $c))
        (call $put_str (i32.const 388) (i32.const 4))
        (call $put_int (local.get $res))
        (call $putc (i32.const 10))))
    (call $putc (i32.const 10))
    (if (local.get $validate)
      (then
        (call $put_str (i32.const 424) (i32.const 20))
        (call $put_str (local.get $ptr) (local.get $len))
        (call $put_str (i32.const 448) (i32.const 5))
        (if (local.get $res)
          (then (call $put_str (i32.const 456) (i32.const 7)))
          (else (call $put_str (i32.const 464) (i32.const 9)))))
      (else
        (call $put_str (i32.const 400) (i32.const 21))
        (call $put_str (local.get $ptr) (local.get $len))
        (call $put_str (i32.const 448) (i32.const 5))
        (call $put_int (local.get $res))))
    (call $putc (i32.const 46)) ;; '.'
    (call $putc (i32.const 10)))

  (func (export "_start")
    ;; run(ptr, len, validate, verbose), as the Python test list
    (call $run (i32.const 600) (i32.const 3)  (i32.const 0) (i32.const 1))
    (call $run (i32.const 604) (i32.const 4)  (i32.const 1) (i32.const 1))
    (call $run (i32.const 609) (i32.const 4)  (i32.const 1) (i32.const 1))
    (call $run (i32.const 614) (i32.const 5)  (i32.const 0) (i32.const 1))
    (call $run (i32.const 620) (i32.const 6)  (i32.const 1) (i32.const 1))
    (call $run (i32.const 627) (i32.const 6)  (i32.const 1) (i32.const 1))
    (call $run (i32.const 634) (i32.const 12) (i32.const 0) (i32.const 0))
    (call $run (i32.const 647) (i32.const 13) (i32.const 1) (i32.const 0))
    (call $run (i32.const 661) (i32.const 13) (i32.const 1) (i32.const 0))
    (call $flush))
)
