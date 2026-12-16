;; Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
;; Transliterated from main_go.go (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024     "Input:  "              1040   "Output: "
  ;;   2048     test 1 (25 bytes)       2112   test 2 (21 bytes)
  ;;   1056     "TOKEN  STACK"
  ;;   4096..   output buffer (12 KB, flushed once at the end)
  ;;   16384..  scratch for the expression being built, 16896.. for its Node(...) repr
  ;;   20480..  the stack: 16 slots of 528 bytes (prec i32, len i32, 256 bytes of text,
  ;;            repr len i32, 256 bytes of repr in the style of main_py)
  (global $out (mut i32) (i32.const 4096))
  (global $tl (mut i32) (i32.const 0))
  (global $rl (mut i32) (i32.const 0))
  (global $sp (mut i32) (i32.const 0))

  (data (i32.const 1024) "Input:  ")
  (data (i32.const 1040) "Output: ")
  (data (i32.const 1056) "TOKEN  STACK")
  (data (i32.const 2048) "3 4 2 * 1 5 - 2 3 ^ ^ / +")
  (data (i32.const 2112) "1 2 + 3 4 + ^ 5 6 + ^")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_mem (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the stack ----
  (func $slot (param $i i32) (result i32)
    (i32.add (i32.const 20480) (i32.mul (local.get $i) (i32.const 528))))

  (func $tput (param $c i32)
    (i32.store8 (i32.add (i32.const 16384) (global.get $tl)) (local.get $c))
    (global.set $tl (i32.add (global.get $tl) (i32.const 1))))

  (func $rput (param $c i32)
    (i32.store8 (i32.add (i32.const 16896) (global.get $rl)) (local.get $c))
    (global.set $rl (i32.add (global.get $rl) (i32.const 1))))

  ;; append a slot's repr to the scratch repr
  (func $rapp_slot (param $s i32) (local $n i32)
    (local.set $n (i32.load offset=264 (local.get $s)))
    (memory.copy (i32.add (i32.const 16896) (global.get $rl))
                 (i32.add (local.get $s) (i32.const 268))
                 (local.get $n))
    (global.set $rl (i32.add (global.get $rl) (local.get $n))))

  ;; print the stack after a token, as main_py does: token padded to 7, then [repr, repr, ...]
  (func $trace (param $ptr i32) (param $n i32) (local $k i32) (local $s i32)
    (call $put_mem (local.get $ptr) (local.get $n))
    (block $padded
      (loop $pad
        (br_if $padded (i32.ge_u (local.get $n) (i32.const 7)))
        (call $putc (i32.const 32))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $pad)))
    (call $putc (i32.const 91))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (global.get $sp)))
        (if (local.get $k)
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (local.set $s (call $slot (local.get $k)))
        (call $put_mem (i32.add (local.get $s) (i32.const 268)) (i32.load offset=264 (local.get $s)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93))
    (call $putc (i32.const 10)))

  ;; append a slot's text to the scratch expression, in parentheses when $paren is 1
  (func $tapp_slot (param $s i32) (param $paren i32) (local $n i32)
    (if (local.get $paren) (then (call $tput (i32.const 40))))
    (local.set $n (i32.load offset=4 (local.get $s)))
    (memory.copy (i32.add (i32.const 16384) (global.get $tl))
                 (i32.add (local.get $s) (i32.const 8))
                 (local.get $n))
    (global.set $tl (i32.add (global.get $tl) (local.get $n)))
    (if (local.get $paren) (then (call $tput (i32.const 41)))))

  ;; ---- the algorithm: convert the RPN text at $ptr, $len; the result is slot 0 ----
  (func $convert (param $ptr i32) (param $len i32)
    (local $i i32) (local $start i32) (local $tlen i32) (local $c i32)
    (local $p i32) (local $ra i32) (local $lhs i32) (local $rhs i32)
    (global.set $sp (i32.const 0))
    (call $put_mem (i32.const 1056) (i32.const 12))
    (call $putc (i32.const 10))
    (block $done
      (loop $tokens
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (if (i32.eq (i32.load8_u (i32.add (local.get $ptr) (local.get $i))) (i32.const 32))
          (then
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $tokens)))
        (local.set $start (local.get $i))
        (block $endtok
          (loop $scan
            (br_if $endtok (i32.ge_u (local.get $i) (local.get $len)))
            (br_if $endtok (i32.eq (i32.load8_u (i32.add (local.get $ptr) (local.get $i))) (i32.const 32)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $scan)))
        (local.set $tlen (i32.sub (local.get $i) (local.get $start)))
        (local.set $c (i32.load8_u (i32.add (local.get $ptr) (local.get $start))))
        (local.set $p (i32.const 0))
        (local.set $ra (i32.const 0))
        (if (i32.eq (local.get $tlen) (i32.const 1))
          (then
            (if (i32.eq (local.get $c) (i32.const 94))      ;; ^
              (then (local.set $p (i32.const 4)) (local.set $ra (i32.const 1))))
            (if (i32.or (i32.eq (local.get $c) (i32.const 42)) (i32.eq (local.get $c) (i32.const 47)))  ;; * /
              (then (local.set $p (i32.const 3))))
            (if (i32.or (i32.eq (local.get $c) (i32.const 43)) (i32.eq (local.get $c) (i32.const 45)))  ;; + -
              (then (local.set $p (i32.const 2))))))
        (if (i32.ne (local.get $p) (i32.const 0))
          (then
            (local.set $rhs (call $slot (i32.sub (global.get $sp) (i32.const 1))))
            (local.set $lhs (call $slot (i32.sub (global.get $sp) (i32.const 2))))
            (global.set $tl (i32.const 0))
            (call $tapp_slot (local.get $lhs)
              (i32.or (i32.lt_s (i32.load (local.get $lhs)) (local.get $p))
                      (i32.and (i32.eq (i32.load (local.get $lhs)) (local.get $p)) (local.get $ra))))
            (call $tput (i32.const 32))
            (call $tput (local.get $c))
            (call $tput (i32.const 32))
            (call $tapp_slot (local.get $rhs)
              (i32.or (i32.lt_s (i32.load (local.get $rhs)) (local.get $p))
                      (i32.and (i32.eq (i32.load (local.get $rhs)) (local.get $p)) (i32.eqz (local.get $ra)))))
            (global.set $rl (i32.const 0))
            (call $rput (i32.const 78)) (call $rput (i32.const 111)) (call $rput (i32.const 100))
            (call $rput (i32.const 101)) (call $rput (i32.const 40))   ;; Node(
            (call $rapp_slot (local.get $rhs))
            (call $rput (i32.const 44)) (call $rput (i32.const 39))    ;; ,'
            (call $rput (local.get $c))
            (call $rput (i32.const 39)) (call $rput (i32.const 44))    ;; ',
            (call $rapp_slot (local.get $lhs))
            (call $rput (i32.const 41))                                ;; )
            (memory.copy (i32.add (local.get $lhs) (i32.const 268)) (i32.const 16896) (global.get $rl))
            (i32.store offset=264 (local.get $lhs) (global.get $rl))
            (memory.copy (i32.add (local.get $lhs) (i32.const 8)) (i32.const 16384) (global.get $tl))
            (i32.store offset=4 (local.get $lhs) (global.get $tl))
            (i32.store (local.get $lhs) (local.get $p))
            (global.set $sp (i32.sub (global.get $sp) (i32.const 1))))
          (else
            (local.set $lhs (call $slot (global.get $sp)))
            (i32.store (local.get $lhs) (i32.const 9))
            (i32.store offset=4 (local.get $lhs) (local.get $tlen))
            (memory.copy (i32.add (local.get $lhs) (i32.const 8))
                         (i32.add (local.get $ptr) (local.get $start))
                         (local.get $tlen))
            (i32.store8 offset=268 (local.get $lhs) (i32.const 39))
            (memory.copy (i32.add (local.get $lhs) (i32.const 269))
                         (i32.add (local.get $ptr) (local.get $start))
                         (local.get $tlen))
            (i32.store8 (i32.add (i32.add (local.get $lhs) (i32.const 269)) (local.get $tlen)) (i32.const 39))
            (i32.store offset=264 (local.get $lhs) (i32.add (local.get $tlen) (i32.const 2)))
            (global.set $sp (i32.add (global.get $sp) (i32.const 1)))))
        (call $trace (i32.add (local.get $ptr) (local.get $start)) (local.get $tlen))
        (br $tokens))))

  (func $run (param $ptr i32) (param $len i32) (local $s i32)
    (call $convert (local.get $ptr) (local.get $len))
    (call $put_mem (i32.const 1024) (i32.const 8))
    (call $put_mem (local.get $ptr) (local.get $len))
    (call $putc (i32.const 10))
    (local.set $s (call $slot (i32.const 0)))
    (call $put_mem (i32.const 1040) (i32.const 8))
    (call $put_mem (i32.add (local.get $s) (i32.const 8)) (i32.load offset=4 (local.get $s)))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $run (i32.const 2048) (i32.const 25))
    (call $putc (i32.const 10))
    (call $run (i32.const 2112) (i32.const 21))
    (call $flush)))
