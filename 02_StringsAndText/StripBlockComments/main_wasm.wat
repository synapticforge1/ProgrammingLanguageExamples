;; Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; The delimiters are fixed to /* and */ (data at 64 and 66); the sample texts are the shared test data.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 2)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   64..65   "/*"     66..67  "*/"
  ;;   1024     sample 1 (262 bytes)   2048  sample 2 (269 bytes)
  ;;   3072     title 1 (35 bytes)    3200  title 2 (31 bytes)
  ;;   8192..   output buffer (flushed once at the end)    16384..  heap for the stripped copies
  (global $out (mut i32) (i32.const 8192))
  (global $heap (mut i32) (i32.const 16384))
  (global $rlen (mut i32) (i32.const 0))

  (data (i32.const 64) "/**/")
  (data (i32.const 1024) "  /**\n   * Some comments\n   * longer comments here that we can parse.\n   *\n   * Rahoo \n   */\n   function subroutine() {\n    a = /* inline comment */ b + c ;\n   }\n   /*/ <-- tricky comments */\n\n   /**\n    * Another comment.\n    */\n    function something() {\n    }")
  (data (i32.const 2048) "  /**\n   * Some comments\n   * longer comments here that we can parse.\n   *\n   * Rahoo \n   *//*\n   function subroutine() {\n    a = /* inline comment */ b + c ;\n   }\n   /*/ <-- tricky comments */\n   */\n   /**\n    * Another comment.\n    */\n    function something() {\n    }")
  (data (i32.const 3072) "\nNON-NESTED BLOCK COMMENT EXAMPLE:\n")
  (data (i32.const 3200) "\nNESTED BLOCK COMMENT EXAMPLE:\n")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (local $e i32)
    (local.set $e (i32.add (local.get $p) (local.get $n)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $e)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; ---- string helpers ----
  ;; index of the 2-byte delimiter at $pat inside [$p, $p+$n), or -1
  (func $find (param $p i32) (param $n i32) (param $pat i32) (result i32)
    (local $i i32)
    (block $none
      (loop $next
        (br_if $none (i32.ge_s (local.get $i) (i32.sub (local.get $n) (i32.const 1))))
        (if (i32.and
              (i32.eq (i32.load8_u (i32.add (local.get $p) (local.get $i))) (i32.load8_u (local.get $pat)))
              (i32.eq (i32.load8_u (i32.add (i32.add (local.get $p) (local.get $i)) (i32.const 1)))
                      (i32.load8_u (i32.add (local.get $pat) (i32.const 1)))))
          (then (return (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const -1))

  ;; copy $n bytes from $src to $dst
  (func $copy (param $dst i32) (param $src i32) (param $n i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store8 (i32.add (local.get $dst) (local.get $i))
                    (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; Strips first nest of block comments; returns the pointer, its length goes to $rlen
  (func $commentstripper1 (param $p i32) (param $n i32) (result i32)
    (local $idx i32) (local $rp i32) (local $rl i32) (local $j i32) (local $newlen i32) (local $o i32)
    (local.set $idx (call $find (local.get $p) (local.get $n) (i32.const 64)))
    (if (i32.lt_s (local.get $idx) (i32.const 0))
      (then
        (global.set $rlen (local.get $n))
        (return (local.get $p))))
    (local.set $rp (call $commentstripper1
      (i32.add (local.get $p) (i32.add (local.get $idx) (i32.const 2)))
      (i32.sub (local.get $n) (i32.add (local.get $idx) (i32.const 2)))))
    (local.set $rl (global.get $rlen))
    (local.set $j (call $find (local.get $rp) (local.get $rl) (i32.const 66)))
    ;; assert the closing delimiter exists
    (if (i32.lt_s (local.get $j) (i32.const 0)) (then unreachable))
    (local.set $newlen (i32.add (local.get $idx)
      (i32.sub (local.get $rl) (i32.add (local.get $j) (i32.const 2)))))
    (local.set $o (global.get $heap))
    (global.set $heap (i32.add (local.get $o) (local.get $newlen)))
    (call $copy (local.get $o) (local.get $p) (local.get $idx))
    (call $copy (i32.add (local.get $o) (local.get $idx))
                (i32.add (local.get $rp) (i32.add (local.get $j) (i32.const 2)))
                (i32.sub (local.get $rl) (i32.add (local.get $j) (i32.const 2))))
    (global.set $rlen (local.get $newlen))
    (local.get $o))

  ;; Strips nests of block comments
  (func $commentstripper (param $p i32) (param $n i32) (result i32)
    (loop $again
      (if (i32.ge_s (call $find (local.get $p) (local.get $n) (i32.const 64)) (i32.const 0))
        (then
          (local.set $p (call $commentstripper1 (local.get $p) (local.get $n)))
          (local.set $n (global.get $rlen))
          (br $again))))
    (global.set $rlen (local.get $n))
    (local.get $p))

  (func $show (param $title i32) (param $tlen i32) (param $p i32) (param $n i32)
    (local $r i32)
    (call $put_str (local.get $title) (local.get $tlen))
    (local.set $r (call $commentstripper (local.get $p) (local.get $n)))
    (call $put_str (local.get $r) (global.get $rlen))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $show (i32.const 3072) (i32.const 35) (i32.const 1024) (i32.const 262))
    (call $show (i32.const 3200) (i32.const 31) (i32.const 2048) (i32.const 269))
    (call $flush))
)
