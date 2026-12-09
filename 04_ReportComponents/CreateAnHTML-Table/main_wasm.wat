;; Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the fixed table, 5 rows x 3 i32
  ;;   2048..   text pieces              4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; Fixed table (rows 1-5, columns X, Y, Z) instead of random numbers, as little-endian i32 values:
  ;; 4821 7305 1962 / 9140 2577 6038 / 3316 8891 5724 / 7059 1483 9276 / 2648 6512 3897
  (data (i32.const 1024)
    "\d5\12\00\00" "\89\1c\00\00" "\aa\07\00\00" "\b4\23\00\00" "\11\0a\00\00" "\96\17\00\00" "\f4\0c\00\00" "\bb\22\00\00" "\5c\16\00\00" "\93\1b\00\00" "\cb\05\00\00" "\3c\24\00\00" "\58\0a\00\00" "\70\19\00\00" "\39\0f\00\00")

  ;; text pieces: 2048 (57) head, 2112 (35) row start, 2160 (5) "</td>", 2176 (4) "<td>", 2192 (6) "</tr>\n", 2208 (9) "</table>\n"
  (data (i32.const 2048) "<table>\n<tr><th></th><th>X</th><th>Y</th><th>Z</th></tr>\n")
  (data (i32.const 2112) "<tr><td style=\"font-weight: bold;\">")
  (data (i32.const 2160) "</td>")
  (data (i32.const 2176) "<td>")
  (data (i32.const 2192) "</tr>\n")
  (data (i32.const 2208) "</table>\n")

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

  (func (export "_start") (local $r i32) (local $c i32)
    (call $put_str (i32.const 2048) (i32.const 57))
    (local.set $r (i32.const 0))
    (block $rows_done
      (loop $row
        (br_if $rows_done (i32.ge_u (local.get $r) (i32.const 5)))
        (call $put_str (i32.const 2112) (i32.const 35))
        (call $put_int (i32.add (local.get $r) (i32.const 1)))
        (call $put_str (i32.const 2160) (i32.const 5))
        (local.set $c (i32.const 0))
        (block $cols_done
          (loop $col
            (br_if $cols_done (i32.ge_u (local.get $c) (i32.const 3)))
            (call $put_str (i32.const 2176) (i32.const 4))
            (call $put_int
              (i32.load (i32.add (i32.const 1024)
                (i32.shl (i32.add (i32.mul (local.get $r) (i32.const 3)) (local.get $c)) (i32.const 2)))))
            (call $put_str (i32.const 2160) (i32.const 5))
            (local.set $c (i32.add (local.get $c) (i32.const 1)))
            (br $col)))
        (call $put_str (i32.const 2192) (i32.const 6))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $row)))
    (call $put_str (i32.const 2208) (i32.const 9))
    (call $flush)))
