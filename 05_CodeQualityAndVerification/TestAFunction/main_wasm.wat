;; Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The task asks for a well-known test library; this collection uses plain asserts in one runnable file (D14). A failed check executes `unreachable`, which traps and stops the program.
;; WebAssembly text format using WASI for output. Run: wat2wasm main_wasm.wat -o main.wasm && wasmtime run main.wasm
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 4)
  ;; Memory layout:
  ;;   0..7 iovec   8..11 bytes written   16.. "All tests passed!\n" (18)
  ;;   64.. test cases: (offset, length, expected) as three i32 each, 9 cases
  ;;   256.. the case strings: "" "a" "aa" "baa" "baab" "ba_ab" "ba_ ab" "ba _ ab" "abab"
  ;;   65536.. x = "ab" * 2^15 (65536 bytes), followed by x reversed: the 131072-byte long palindrome
  (data (i32.const 16) "All tests passed!\n")
  (data (i32.const 256) "aaabaabaabba_abba_ abba _ ababab")
  (data (i32.const 64)
    "\00\01\00\00" "\00\00\00\00" "\01\00\00\00"   ;; ""         true
    "\00\01\00\00" "\01\00\00\00" "\01\00\00\00"   ;; "a"        true
    "\01\01\00\00" "\02\00\00\00" "\01\00\00\00"   ;; "aa"       true
    "\03\01\00\00" "\03\00\00\00" "\00\00\00\00"   ;; "baa"      false
    "\06\01\00\00" "\04\00\00\00" "\01\00\00\00"   ;; "baab"     true
    "\0a\01\00\00" "\05\00\00\00" "\01\00\00\00"   ;; "ba_ab"    true
    "\0f\01\00\00" "\06\00\00\00" "\00\00\00\00"   ;; "ba_ ab"   false
    "\15\01\00\00" "\07\00\00\00" "\01\00\00\00"   ;; "ba _ ab"  true
    "\1c\01\00\00" "\04\00\00\00" "\00\00\00\00")  ;; "abab"     false

  ;; is_palindrome(s) == (s == s[::-1])
  (func $is_palindrome (param $p i32) (param $n i32) (result i32)
    (local $i i32) (local $j i32)
    (local.set $i (local.get $p))
    (local.set $j (i32.sub (i32.add (local.get $p) (local.get $n)) (i32.const 1)))
    (block $done
      (loop $cmp
        (br_if $done (i32.ge_s (local.get $i) (local.get $j)))
        (if (i32.ne (i32.load8_u (local.get $i)) (i32.load8_u (local.get $j)))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (local.set $j (i32.sub (local.get $j) (i32.const 1)))
        (br $cmp)))
    (i32.const 1))

  (func $check (param $ok i32)
    (if (i32.eqz (local.get $ok)) (then (unreachable))))

  (func $main (export "_start")
    (local $k i32) (local $t i32) (local $xlen i32) (local $i i32)
    ;; for input_str, expected in test_cases: assert is_palindrome(input_str) == expected
    (block $cases_done
      (loop $case
        (br_if $cases_done (i32.ge_u (local.get $k) (i32.const 9)))
        (local.set $t (i32.add (i32.const 64) (i32.mul (local.get $k) (i32.const 12))))
        (call $check (i32.eq
          (call $is_palindrome (i32.load (local.get $t)) (i32.load offset=4 (local.get $t)))
          (i32.load offset=8 (local.get $t))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $case)))

    ;; x = 'ab' * 2**15
    (local.set $i (i32.const 0))
    (block $x_done
      (loop $fill
        (br_if $x_done (i32.ge_u (local.get $i) (i32.const 32768)))
        (i32.store16 (i32.add (i32.const 65536) (i32.shl (local.get $i) (i32.const 1))) (i32.const 0x6261)) ;; "ab"
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $fill)))
    (local.set $xlen (i32.shl (local.get $i) (i32.const 1)))
    (call $check (i32.eq (local.get $xlen) (i32.const 65536)))
    ;; long_palindrome = x + x[::-1]
    (local.set $i (i32.const 0))
    (block $r_done
      (loop $rev
        (br_if $r_done (i32.ge_u (local.get $i) (local.get $xlen)))
        (i32.store8 (i32.add (i32.add (i32.const 65536) (local.get $xlen)) (local.get $i))
                    (i32.load8_u (i32.sub (i32.add (i32.const 65536) (local.get $xlen))
                                          (i32.add (local.get $i) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $rev)))
    (call $check (call $is_palindrome (i32.const 65536) (i32.shl (local.get $xlen) (i32.const 1))))
    (call $check (i32.eq (i32.shl (local.get $xlen) (i32.const 1)) (i32.const 131072)))

    (i32.store (i32.const 0) (i32.const 16))
    (i32.store (i32.const 4) (i32.const 18))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))
)
