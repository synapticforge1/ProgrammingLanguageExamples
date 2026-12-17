;; Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Prints the same escape bytes and countdown as main_py.py.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; iovec at 0 (buf ptr, len), result at 8, digit buffer at 12 (digit then newline)
  ;; 16: ESC [ ? 1 0 4 9 h ESC [ H \n "Alternate buffer!\n"   (8+3+1+18 = 30 bytes)
  (data (i32.const 16) "\1b[?1049h\1b[H\nAlternate buffer!\n")
  ;; 64: "Going back in: " (15 bytes)
  (data (i32.const 64) "Going back in: ")
  ;; 96: ESC [ ? 1 0 4 9 l \n (9 bytes)
  (data (i32.const 96) "\1b[?1049l\n")

  (func $write (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func $main (export "_start")
    (local $i i32)
    (call $write (i32.const 16) (i32.const 30))
    (local.set $i (i32.const 5))
    (loop $count
      (call $write (i32.const 64) (i32.const 15))
      (i32.store8 (i32.const 12) (i32.add (i32.const 48) (local.get $i)))
      (i32.store8 (i32.const 13) (i32.const 10))
      (call $write (i32.const 12) (i32.const 2))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $count (i32.gt_s (local.get $i) (i32.const 0))))
    (call $write (i32.const 96) (i32.const 9)))
)
