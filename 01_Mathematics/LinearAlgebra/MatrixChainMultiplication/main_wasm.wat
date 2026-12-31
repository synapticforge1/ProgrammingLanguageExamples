;; Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; The parenthesization listing of main_py.py is produced without building strings: $tree prints the idx-th tree
;; of the n matrices numbered from k, counting trees with $cat (the Catalan numbers) to pick the split.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the three dimension lists (i32)
  ;;   2048.. text pieces               4096.. output buffer (flushed once at the end)
  ;;   8192.. m (cost matrix, 16x16 i32)   10240.. s (split matrix, 16x16 i32)
  (global $out (mut i32) (i32.const 4096))

  ;; 5, 6, 3, 1
  (data (i32.const 1024) "\05\00\00\00\06\00\00\00\03\00\00\00\01\00\00\00")
  ;; 1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2
  (data (i32.const 1040) "\01\00\00\00\05\00\00\00\19\00\00\00\1e\00\00\00\64\00\00\00\46\00\00\00\02\00\00\00\01\00\00\00\64\00\00\00\fa\00\00\00\01\00\00\00\e8\03\00\00\02\00\00\00")
  ;; 1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10
  (data (i32.const 1092) "\e8\03\00\00\01\00\00\00\f4\01\00\00\0c\00\00\00\01\00\00\00\bc\02\00\00\c4\09\00\00\03\00\00\00\02\00\00\00\05\00\00\00\0e\00\00\00\0a\00\00\00")
  (data (i32.const 2048) "Dims  : [")   ;; 9 bytes
  (data (i32.const 2064) "Order : ")    ;; 8 bytes
  (data (i32.const 2080) "Cost  : ")    ;; 8 bytes
  (data (i32.const 2096) ", ")          ;; 2 bytes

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

  ;; ---- parenthesization listing ----
  ;; number of ways to put the parentheses on n matrices
  (func $cat (param $n i32) (result i32) (local $i i32) (local $sum i32)
    (if (i32.le_s (local.get $n) (i32.const 2)) (then (return (i32.const 1))))
    (local.set $i (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $sum (i32.add (local.get $sum)
          (i32.mul (call $cat (local.get $i)) (call $cat (i32.sub (local.get $n) (local.get $i))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $sum))

  ;; print the idx-th way (in main_py.py's order) to put the parentheses on n matrices numbered from k
  (func $tree (param $n i32) (param $k i32) (param $idx i32) (local $i i32) (local $cr i32) (local $cnt i32)
    (if (i32.eq (local.get $n) (i32.const 1))
      (then (call $put_int (local.get $k)) (return)))
    (if (i32.eq (local.get $n) (i32.const 2))
      (then
        (call $putc (i32.const 91))
        (call $put_int (local.get $k))
        (call $put_str (i32.const 2096) (i32.const 2))
        (call $put_int (i32.add (local.get $k) (i32.const 1)))
        (call $putc (i32.const 93))
        (return)))
    (local.set $i (i32.const 1))
    (loop $next
      (local.set $cr (call $cat (i32.sub (local.get $n) (local.get $i))))
      (local.set $cnt (i32.mul (call $cat (local.get $i)) (local.get $cr)))
      (if (i32.lt_u (local.get $idx) (local.get $cnt))
        (then
          (call $putc (i32.const 91))
          (call $tree (local.get $i) (local.get $k) (i32.div_u (local.get $idx) (local.get $cr)))
          (call $put_str (i32.const 2096) (i32.const 2))
          (call $tree (i32.sub (local.get $n) (local.get $i)) (i32.add (local.get $k) (local.get $i))
                      (i32.rem_u (local.get $idx) (local.get $cr)))
          (call $putc (i32.const 93))
          (return)))
      (local.set $idx (i32.sub (local.get $idx) (local.get $cnt)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $next)))

  ;; ---- the dynamic programme (Rosetta Code C solution) ----
  (func $m_addr (param $i i32) (param $j i32) (result i32)
    (i32.add (i32.const 8192) (i32.shl (i32.add (i32.shl (local.get $i) (i32.const 4)) (local.get $j)) (i32.const 2))))
  (func $s_addr (param $i i32) (param $j i32) (result i32)
    (i32.add (i32.const 10240) (i32.shl (i32.add (i32.shl (local.get $i) (i32.const 4)) (local.get $j)) (i32.const 2))))

  (func $order (param $i i32) (param $j i32) (local $k i32)
    (if (i32.eq (local.get $i) (local.get $j))
      (then (call $putc (i32.add (i32.const 65) (local.get $i))))
      (else
        (local.set $k (i32.load (call $s_addr (local.get $i) (local.get $j))))
        (call $putc (i32.const 40))
        (call $order (local.get $i) (local.get $k))
        (call $order (i32.add (local.get $k) (i32.const 1)) (local.get $j))
        (call $putc (i32.const 41)))))

  ;; dims: address of the list, cnt: its length
  (func $run (param $dims i32) (param $cnt i32)
    (local $n i32) (local $len i32) (local $i i32) (local $j i32) (local $k i32) (local $cost i32) (local $x i32)
    (local.set $n (i32.sub (local.get $cnt) (i32.const 1)))
    ;; clear m and s
    (local.set $x (i32.const 0))
    (block $cleared
      (loop $clear
        (br_if $cleared (i32.ge_u (local.get $x) (i32.const 256)))
        (i32.store (i32.add (i32.const 8192) (i32.shl (local.get $x) (i32.const 2))) (i32.const 0))
        (i32.store (i32.add (i32.const 10240) (i32.shl (local.get $x) (i32.const 2))) (i32.const 0))
        (local.set $x (i32.add (local.get $x) (i32.const 1)))
        (br $clear)))
    (local.set $len (i32.const 1))
    (block $lens
      (loop $len_loop
        (br_if $lens (i32.ge_s (local.get $len) (local.get $n)))
        (local.set $i (i32.const 0))
        (block $is
          (loop $i_loop
            (br_if $is (i32.ge_s (local.get $i) (i32.sub (local.get $n) (local.get $len))))
            (local.set $j (i32.add (local.get $i) (local.get $len)))
            (i32.store (call $m_addr (local.get $i) (local.get $j)) (i32.const 2147483647))
            (local.set $k (local.get $i))
            (block $ks
              (loop $k_loop
                (br_if $ks (i32.ge_s (local.get $k) (local.get $j)))
                (local.set $cost
                  (i32.add
                    (i32.add
                      (i32.load (call $m_addr (local.get $i) (local.get $k)))
                      (i32.load (call $m_addr (i32.add (local.get $k) (i32.const 1)) (local.get $j))))
                    (i32.mul
                      (i32.mul
                        (i32.load (i32.add (local.get $dims) (i32.shl (local.get $i) (i32.const 2))))
                        (i32.load (i32.add (local.get $dims) (i32.shl (i32.add (local.get $k) (i32.const 1)) (i32.const 2)))))
                      (i32.load (i32.add (local.get $dims) (i32.shl (i32.add (local.get $j) (i32.const 1)) (i32.const 2)))))))
                (if (i32.lt_s (local.get $cost) (i32.load (call $m_addr (local.get $i) (local.get $j))))
                  (then
                    (i32.store (call $m_addr (local.get $i) (local.get $j)) (local.get $cost))
                    (i32.store (call $s_addr (local.get $i) (local.get $j)) (local.get $k))))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
                (br $k_loop)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $i_loop)))
        (local.set $len (i32.add (local.get $len) (i32.const 1)))
        (br $len_loop)))
    ;; Dims  : [..]
    (call $put_str (i32.const 2048) (i32.const 9))
    (local.set $x (i32.const 0))
    (block $ds
      (loop $d_loop
        (br_if $ds (i32.ge_s (local.get $x) (local.get $cnt)))
        (if (i32.gt_s (local.get $x) (i32.const 0))
          (then (call $put_str (i32.const 2096) (i32.const 2))))
        (call $put_int (i32.load (i32.add (local.get $dims) (i32.shl (local.get $x) (i32.const 2)))))
        (local.set $x (i32.add (local.get $x) (i32.const 1)))
        (br $d_loop)))
    (call $putc (i32.const 93))
    (call $putc (i32.const 10))
    ;; Order : ..
    (call $put_str (i32.const 2064) (i32.const 8))
    (call $order (i32.const 0) (i32.sub (local.get $n) (i32.const 1)))
    (call $putc (i32.const 10))
    ;; Cost  : ..
    (call $put_str (i32.const 2080) (i32.const 8))
    (call $put_int (i32.load (call $m_addr (i32.const 0) (i32.sub (local.get $n) (i32.const 1)))))
    (call $putc (i32.const 10))
    (call $putc (i32.const 10)))

  (func (export "_start") (local $x i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $x) (call $cat (i32.const 4))))
        (call $tree (i32.const 4) (i32.const 0) (local.get $x))
        (call $putc (i32.const 10))
        (local.set $x (i32.add (local.get $x) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10))
    (call $run (i32.const 1024) (i32.const 4))
    (call $run (i32.const 1040) (i32.const 13))
    (call $run (i32.const 1092) (i32.const 12))
    (call $flush)))
