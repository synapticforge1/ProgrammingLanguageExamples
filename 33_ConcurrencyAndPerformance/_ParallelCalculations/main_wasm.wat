;; Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Computed sequentially: WASI preview 1 has no threads, so the six lowest-factor searches run one after another.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   the six numbers (i64, little-endian)      1100..  their lowest factors (i64)
  ;;   2048..   text constants                            4096..  output buffer (flushed once)
  (global $out (mut i32) (i32.const 4096))
  (global $nums i32 (i32.const 1024))
  (global $lows i32 (i32.const 1100))
  (global $count i32 (i32.const 6))

  ;; 112272537195293, 112582718962171, 112272537095293, 115280098190773, 115797840077099, 1099726829285419
  (data (i32.const 1024)
    "\1d\93\b2\7c\1c\66\00\00" "\fb\b9\f8\b4\64\66\00\00" "\7d\0c\b1\7c\1c\66\00\00"
    "\b5\65\4d\bd\d8\68\00\00" "\2b\a1\1f\49\51\69\00\00" "\2b\70\02\1b\32\e8\03\00")

  (data (i32.const 2048) "For these numbers:\0a")                                  ;; 19 bytes
  (data (i32.const 2080) "The one with the largest minimum prime factor is ")      ;; 49 bytes
  (data (i32.const 2140) ":\0a")                                                   ;; 2 bytes
  (data (i32.const 2144) "All its prime factors in order are: [")                  ;; 37 bytes
  (data (i32.const 2184) "]\0a")                                                   ;; 2 bytes
  (data (i32.const 2188) ", ")                                                     ;; 2 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next))))

  (func $put_u64 (param $v i64) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.wrap_i64 (i64.add (i64.const 48) (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the algorithm ----
  ;; lowest_factor(n, start): 2 if n is even, else the first odd divisor from start up to floor(sqrt(n)), else n
  (func $lowest_factor (param $n i64) (param $start i64) (result i64)
    (local $search_max i64) (local $i i64)
    (if (i64.eqz (i64.rem_u (local.get $n) (i64.const 2)))
      (then (return (i64.const 2))))
    (local.set $search_max
      (i64.add
        (i64.trunc_f64_u (f64.sqrt (f64.convert_i64_u (local.get $n))))
        (i64.const 1)))
    (local.set $i (local.get $start))
    (block $done
      (loop $next
        (br_if $done (i64.ge_u (local.get $i) (local.get $search_max)))
        (if (i64.eqz (i64.rem_u (local.get $n) (local.get $i)))
          (then (return (local.get $i))))
        (local.set $i (i64.add (local.get $i) (i64.const 2)))
        (br $next)))
    (local.get $n))

  (func $num (param $i i32) (result i64)
    (i64.load (i32.add (global.get $nums) (i32.shl (local.get $i) (i32.const 3)))))

  (func $low (param $i i32) (result i64)
    (i64.load (i32.add (global.get $lows) (i32.shl (local.get $i) (i32.const 3)))))

  (func $start (local $i i32) (local $best i32) (local $n i64) (local $lowest i64) (local $first i32)
    ;; the six searches, one after another (no threads under WASI preview 1)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $count)))
        (i64.store (i32.add (global.get $lows) (i32.shl (local.get $i) (i32.const 3)))
          (call $lowest_factor (call $num (local.get $i)) (i64.const 3)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))

    (call $put_str (i32.const 2048) (i32.const 19))
    (local.set $i (i32.const 0))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $count)))
        (call $put_u64 (call $num (local.get $i)))
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))

    ;; best = index of the largest lowest factor (ties: the larger number, like Python's max of tuples)
    (local.set $i (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $count)))
        (if (i32.or
              (i64.gt_u (call $low (local.get $i)) (call $low (local.get $best)))
              (i32.and
                (i64.eq (call $low (local.get $i)) (call $low (local.get $best)))
                (i64.gt_u (call $num (local.get $i)) (call $num (local.get $best)))))
          (then (local.set $best (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))

    (local.set $n (call $num (local.get $best)))
    (local.set $lowest (call $low (local.get $best)))
    (call $put_str (i32.const 2080) (i32.const 49))
    (call $put_u64 (local.get $n))
    (call $put_str (i32.const 2140) (i32.const 2))
    (call $put_str (i32.const 2144) (i32.const 37))
    (local.set $first (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i64.le_u (local.get $n) (i64.const 1)))
        (if (i32.eqz (local.get $first))
          (then (call $put_str (i32.const 2188) (i32.const 2))))
        (local.set $first (i32.const 0))
        (call $put_u64 (local.get $lowest))
        (local.set $n (i64.div_u (local.get $n) (local.get $lowest)))
        (local.set $lowest
          (call $lowest_factor (local.get $n)
            (select (local.get $lowest) (i64.const 3) (i64.gt_u (local.get $lowest) (i64.const 3)))))
        (br $next)))
    (call $put_str (i32.const 2184) (i32.const 2))
    (call $flush))

  (func (export "_start")
    (call $start)))
