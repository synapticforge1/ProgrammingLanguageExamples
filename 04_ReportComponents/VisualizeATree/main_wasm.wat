;; Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The trees are stored as token streams: -1 opens a tuple, -2 closes it, -3 ends the tree, others are leaves.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   512.. text   1024.. the three trees
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 512) "\0aTree ")                   ;; 512, 6 bytes
  (data (i32.const 520) " can be pprint'd as:\0a")    ;; 520, 21 bytes

  ;; (1, 2, 3, 4, 5, 6, 7, 8)
  (data (i32.const 1024) "\ff\ff\ff\ff\01\00\00\00\02\00\00\00\03\00\00\00\04\00\00\00\05\00\00\00\06\00\00\00\07\00\00\00\08\00\00\00\fe\ff\ff\ff\fd\ff\ff\ff")
  ;; (1, ((2, 3), (4, (5, ((6, 7), 8)))))
  (data (i32.const 1280) "\ff\ff\ff\ff\01\00\00\00\ff\ff\ff\ff\ff\ff\ff\ff\02\00\00\00\03\00\00\00\fe\ff\ff\ff\ff\ff\ff\ff\04\00\00\00\ff\ff\ff\ff\05\00\00\00\ff\ff\ff\ff\ff\ff\ff\ff\06\00\00\00\07\00\00\00\fe\ff\ff\ff\08\00\00\00\fe\ff\ff\ff\fe\ff\ff\ff\fe\ff\ff\ff\fe\ff\ff\ff\fe\ff\ff\ff\fd\ff\ff\ff")
  ;; ((((1, 2), 3), 4), 5, 6, 7, 8)
  (data (i32.const 1536) "\ff\ff\ff\ff\ff\ff\ff\ff\ff\ff\ff\ff\ff\ff\ff\ff\01\00\00\00\02\00\00\00\fe\ff\ff\ff\03\00\00\00\fe\ff\ff\ff\04\00\00\00\fe\ff\ff\ff\05\00\00\00\06\00\00\00\07\00\00\00\08\00\00\00\fe\ff\ff\ff\fd\ff\ff\ff")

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

  ;; Prints the tree at $addr. mode 0: one line "(1, (2, 3))"; mode 1: the pprint layout,
  ;; where an element that is not first in its tuple starts a new line indented by the depth.
  (func $show (param $addr i32) (param $mode i32)
    (local $t i32) (local $prev i32) (local $depth i32) (local $i i32)
    (block $done
      (loop $next
        (local.set $t (i32.load (local.get $addr)))
        (local.set $addr (i32.add (local.get $addr) (i32.const 4)))
        (br_if $done (i32.eq (local.get $t) (i32.const -3)))
        (if (i32.eq (local.get $t) (i32.const -2))
          (then
            (call $putc (i32.const 41)) ;; ')'
            (local.set $depth (i32.sub (local.get $depth) (i32.const 1)))
            (local.set $prev (i32.const 2)))
          (else
            (if (i32.eq (local.get $prev) (i32.const 2))
              (then
                (if (i32.eqz (local.get $mode))
                  (then (call $putc (i32.const 44)) (call $putc (i32.const 32))) ;; ", "
                  (else
                    (call $putc (i32.const 44)) (call $putc (i32.const 10)) ;; ",\n"
                    (local.set $i (i32.const 0))
                    (block $sp
                      (loop $pad
                        (br_if $sp (i32.ge_u (local.get $i) (local.get $depth)))
                        (call $putc (i32.const 32))
                        (local.set $i (i32.add (local.get $i) (i32.const 1)))
                        (br $pad)))))))
            (if (i32.eq (local.get $t) (i32.const -1))
              (then
                (call $putc (i32.const 40)) ;; '('
                (local.set $depth (i32.add (local.get $depth) (i32.const 1)))
                (local.set $prev (i32.const 1)))
              (else
                (call $put_int (local.get $t))
                (local.set $prev (i32.const 2))))))
        (br $next))))

  (func $tree (param $addr i32)
    (call $put_str (i32.const 512) (i32.const 6))
    (call $show (local.get $addr) (i32.const 0))
    (call $put_str (i32.const 520) (i32.const 21))
    (call $show (local.get $addr) (i32.const 1))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $tree (i32.const 1024))
    (call $tree (i32.const 1280))
    (call $tree (i32.const 1536))
    (call $flush))
)
