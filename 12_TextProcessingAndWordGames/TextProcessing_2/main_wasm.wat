;; Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/readings.txt from the preopened directory ".":
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))

  ;; Memory layout:
  ;;   0..7 iovec   8..11 count result   12..15 opened fd
  ;;   256 "rsc/readings.txt" (16)   288 "File = rsc/readings.txt\n\nDuplicated dates:\n" (43)
  ;;   352 "Total number of records   : " (28)   384 "Number of invalid records : " (28)
  ;;   416 "Number which are all good : " (28)   448 " times)\n" (8)
  ;;   4096..8191 output buffer
  ;;   8192..131071 unique dates in first-seen order: (start of the date in the text, occurrences), 8 bytes each
  ;;   131072..  the file text (1155862 bytes; 22 pages hold up to 1310720 of text)
  (memory (export "memory") 22)
  (data (i32.const 256) "rsc/readings.txt")
  (data (i32.const 288) "File = rsc/readings.txt\n\nDuplicated dates:\n")
  (data (i32.const 352) "Total number of records   : ")
  (data (i32.const 384) "Number of invalid records : ")
  (data (i32.const 416) "Number which are all good : ")
  (data (i32.const 448) " times)\n")
  (global $out (mut i32) (i32.const 4096))
  (global $uniq i32 (i32.const 8192))
  (global $text i32 (i32.const 131072))
  (global $tlen (mut i32) (i32.const 0))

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

  (func $put_int (param $n i32)
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  ;; "(n.nn%)\n" for the percentage part / total * 100, rounded to two decimals
  (func $put_pct (param $part i32) (param $total i32)
    (local $x i32)
    (local.set $x (i32.trunc_f64_s (f64.nearest (f64.mul
      (f64.mul (f64.div (f64.convert_i32_s (local.get $part)) (f64.convert_i32_s (local.get $total))) (f64.const 100))
      (f64.const 100)))))
    (call $putc (i32.const 32))
    (call $putc (i32.const 40))
    (call $put_int (i32.div_u (local.get $x) (i32.const 100)))
    (call $putc (i32.const 46))
    (call $putc (i32.add (i32.const 48) (i32.div_u (i32.rem_u (local.get $x) (i32.const 100)) (i32.const 10))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $x) (i32.const 10))))
    (call $putc (i32.const 37))
    (call $putc (i32.const 41))
    (call $putc (i32.const 10)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $is_space (param $c i32) (result i32)
    (i32.or (i32.eq (local.get $c) (i32.const 32))
      (i32.or (i32.eq (local.get $c) (i32.const 9)) (i32.eq (local.get $c) (i32.const 13)))))

  ;; int(field) for the field [s, e): optional '-' then digits
  (func $parse_int (param $s i32) (param $e i32) (result i32)
    (local $neg i32) (local $v i32)
    (if (i32.eq (i32.load8_u (local.get $s)) (i32.const 45))
      (then (local.set $neg (i32.const 1)) (local.set $s (i32.add (local.get $s) (i32.const 1)))))
    (block $done
      (loop $digits
        (br_if $done (i32.ge_u (local.get $s) (local.get $e)))
        (local.set $v (i32.add (i32.mul (local.get $v) (i32.const 10))
                               (i32.sub (i32.load8_u (local.get $s)) (i32.const 48))))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $digits)))
    (select (i32.sub (i32.const 0) (local.get $v)) (local.get $v) (local.get $neg)))

  ;; 1 when the 10 bytes at a and b are equal (the YYYY-MM-DD datestamps)
  (func $same_date (param $a i32) (param $b i32) (result i32)
    (local $k i32)
    (block $diff
      (loop $cmp
        (br_if $diff (i32.ne (i32.load8_u (i32.add (local.get $a) (local.get $k)))
                             (i32.load8_u (i32.add (local.get $b) (local.get $k)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br_if $cmp (i32.lt_u (local.get $k) (i32.const 10)))
        (return (i32.const 1))))
    (i32.const 0))

  ;; counts one datestamp: bumps its entry, or appends a new one
  (func $add_date (param $d i32) (param $nuniq i32) (result i32)
    (local $k i32) (local $ent i32)
    (block $notfound
      (loop $search
        (br_if $notfound (i32.ge_u (local.get $k) (local.get $nuniq)))
        (local.set $ent (i32.add (global.get $uniq) (i32.shl (local.get $k) (i32.const 3))))
        (if (call $same_date (i32.load (local.get $ent)) (local.get $d))
          (then
            (i32.store (i32.add (local.get $ent) (i32.const 4))
                       (i32.add (i32.load (i32.add (local.get $ent) (i32.const 4))) (i32.const 1)))
            (return (local.get $nuniq))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $search)))
    (local.set $ent (i32.add (global.get $uniq) (i32.shl (local.get $nuniq) (i32.const 3))))
    (i32.store (local.get $ent) (local.get $d))
    (i32.store (i32.add (local.get $ent) (i32.const 4)) (i32.const 1))
    (i32.add (local.get $nuniq) (i32.const 1)))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $p i32) (local $end i32) (local $ls i32)
    (local $count i32) (local $invalid i32) (local $all_good i32) (local $nuniq i32)
    (local $nf i32) (local $good i32) (local $fs i32) (local $date i32) (local $k i32) (local $ent i32)
    ;; open rsc/readings.txt relative to preopened fd 3 and read all of it
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 16) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (global.get $text) (global.get $tlen)))
        (i32.store (i32.const 4) (i32.sub (i32.const 1310720) (global.get $tlen)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (global.set $tlen (i32.add (global.get $tlen) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))

    (local.set $p (global.get $text))
    (local.set $end (i32.add (global.get $text) (global.get $tlen)))
    (block $done
      (loop $line
        (br_if $done (i32.ge_u (local.get $p) (local.get $end)))
        (local.set $ls (local.get $p))
        (block $eol
          (loop $find
            (br_if $eol (i32.ge_u (local.get $p) (local.get $end)))
            (br_if $eol (i32.eq (i32.load8_u (local.get $p)) (i32.const 10)))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $find)))
        (local.set $count (i32.add (local.get $count) (i32.const 1)))
        ;; split the line [ls, p) on whitespace: field 0 is the date, fields 2, 4, .. 48 are flags
        (local.set $nf (i32.const 0))
        (local.set $good (i32.const 0))
        (local.set $k (local.get $ls))
        (loop $fields
          (block $ws_done
            (loop $ws
              (br_if $ws_done (i32.ge_u (local.get $k) (local.get $p)))
              (br_if $ws_done (i32.eqz (call $is_space (i32.load8_u (local.get $k)))))
              (local.set $k (i32.add (local.get $k) (i32.const 1)))
              (br $ws)))
          (if (i32.lt_u (local.get $k) (local.get $p))
            (then
              (local.set $fs (local.get $k))
              (block $word_done
                (loop $word
                  (br_if $word_done (i32.ge_u (local.get $k) (local.get $p)))
                  (br_if $word_done (call $is_space (i32.load8_u (local.get $k))))
                  (local.set $k (i32.add (local.get $k) (i32.const 1)))
                  (br $word)))
              (if (i32.eqz (local.get $nf)) (then (local.set $date (local.get $fs))))
              (if (i32.and (i32.ge_u (local.get $nf) (i32.const 2))
                           (i32.eqz (i32.and (local.get $nf) (i32.const 1))))
                (then
                  (if (i32.ge_s (call $parse_int (local.get $fs) (local.get $k)) (i32.const 1))
                    (then (local.set $good (i32.add (local.get $good) (i32.const 1)))))))
              (local.set $nf (i32.add (local.get $nf) (i32.const 1)))
              (br $fields))))
        (if (i32.eq (local.get $nf) (i32.const 49))
          (then
            (local.set $nuniq (call $add_date (local.get $date) (local.get $nuniq)))
            (if (i32.eq (local.get $good) (i32.const 24))
              (then (local.set $all_good (i32.add (local.get $all_good) (i32.const 1))))))
          (else (local.set $invalid (i32.add (local.get $invalid) (i32.const 1)))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $line)))

    (call $put_str (i32.const 288) (i32.const 43))
    (local.set $k (i32.const 0))
    (block $printed
      (loop $each
        (br_if $printed (i32.ge_u (local.get $k) (local.get $nuniq)))
        (local.set $ent (i32.add (global.get $uniq) (i32.shl (local.get $k) (i32.const 3))))
        (if (i32.gt_u (i32.load (i32.add (local.get $ent) (i32.const 4))) (i32.const 1))
          (then
            (call $putc (i32.const 32))
            (call $putc (i32.const 32))
            (call $put_str (i32.load (local.get $ent)) (i32.const 10))
            (call $putc (i32.const 32))
            (call $putc (i32.const 40))
            (call $put_int (i32.load (i32.add (local.get $ent) (i32.const 4))))
            (call $put_str (i32.const 448) (i32.const 8))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $each)))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 352) (i32.const 28))
    (call $put_int (local.get $count))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 384) (i32.const 28))
    (call $put_int (local.get $invalid))
    (call $put_pct (local.get $invalid) (local.get $count))
    (call $put_str (i32.const 416) (i32.const 28))
    (call $put_int (local.get $all_good))
    (call $put_pct (local.get $all_good) (local.get $count))
    (call $flush))
)
