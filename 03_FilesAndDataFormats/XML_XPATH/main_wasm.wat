;; Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/test3.xml from the preopened directory ".".
;; WASI has no XML parser, so a small hand-written tag search (plain elements and attributes only) stands in for
;; the three XPath queries: //item[1] (first item's upc and stock), //price/text() and //name.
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

  ;; Memory layout: 0..7 iovec, 8..11 count result, 12..15 opened fd,
  ;; 256 "rsc/test3.xml" (13), 288 "item", 296 "price", 304 "name", 312 "upc", 320 "stock", 328 `="`,
  ;; 336 "For the first item :  upc = " (28), 384 " and stock = " (13), 400 "\nThe prices of each item are : " (31),
  ;; 448 "  ", 452 "\n", 464 "\nThe names of each item are as follows :\n" (41),
  ;; 4096.. the document (up to 12000 bytes), 16384.. the output buffer (page 1 holds 65536)
  (memory (export "memory") 1)
  (data (i32.const 256) "rsc/test3.xml")
  (data (i32.const 288) "item")
  (data (i32.const 296) "price")
  (data (i32.const 304) "name")
  (data (i32.const 312) "upc")
  (data (i32.const 320) "stock")
  (data (i32.const 328) "=\22")
  (data (i32.const 336) "For the first item :  upc = ")
  (data (i32.const 384) " and stock = ")
  (data (i32.const 400) "\0aThe prices of each item are : ")
  (data (i32.const 448) "  ")
  (data (i32.const 452) "\0a")
  (data (i32.const 464) "\0aThe names of each item are as follows :\0a")

  (global $doc_len (mut i32) (i32.const 0))
  (global $out_len (mut i32) (i32.const 0))

  ;; The byte of the document at offset i.
  (func $doc_at (param $i i32) (result i32)
    (i32.load8_u (i32.add (i32.const 4096) (local.get $i))))

  ;; Offset of byte c in the document at or after `from`, or -1.
  (func $find_char (param $c i32) (param $from i32) (result i32)
    (local $i i32)
    (local.set $i (local.get $from))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (global.get $doc_len)))
        (if (i32.eq (call $doc_at (local.get $i)) (local.get $c))
          (then (return (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
    (i32.const -1))

  ;; Does the document hold mem[p..p+n] at offset `at`?
  (func $starts_at (param $at i32) (param $p i32) (param $n i32) (result i32)
    (local $i i32)
    (if (i32.gt_u (i32.add (local.get $at) (local.get $n)) (global.get $doc_len))
      (then (return (i32.const 0))))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.ne (call $doc_at (i32.add (local.get $at) (local.get $i)))
                    (i32.load8_u (i32.add (local.get $p) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
    (i32.const 1))

  ;; Is c a byte that ends an element name (space, '>', '/', tab, LF, CR)?
  (func $is_name_end (param $c i32) (result i32)
    (i32.or
      (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 62)))
      (i32.or (i32.eq (local.get $c) (i32.const 47))
              (i32.or (i32.eq (local.get $c) (i32.const 9))
                      (i32.or (i32.eq (local.get $c) (i32.const 10)) (i32.eq (local.get $c) (i32.const 13)))))))

  ;; The next "<tag" start tag at or after `from` (the name must end there), or -1.
  (func $find_open (param $tp i32) (param $tl i32) (param $from i32) (result i32)
    (local $p i32) (local $e i32)
    (local.set $p (call $find_char (i32.const 60) (local.get $from)))
    (block $none
      (loop $l
        (br_if $none (i32.lt_s (local.get $p) (i32.const 0)))
        (local.set $e (i32.add (local.get $p) (i32.add (i32.const 1) (local.get $tl))))
        (if (i32.lt_u (local.get $e) (global.get $doc_len))
          (then
            (if (call $starts_at (i32.add (local.get $p) (i32.const 1)) (local.get $tp) (local.get $tl))
              (then
                (if (call $is_name_end (call $doc_at (local.get $e)))
                  (then (return (local.get $p))))))))
        (local.set $p (call $find_char (i32.const 60) (i32.add (local.get $p) (i32.const 1))))
        (br $l)))
    (i32.const -1))

  (func $put_byte (param $c i32)
    (i32.store8 (i32.add (i32.const 16384) (global.get $out_len)) (local.get $c))
    (global.set $out_len (i32.add (global.get $out_len) (i32.const 1))))

  ;; Append mem[p..p+n] to the output.
  (func $put_mem (param $p i32) (param $n i32)
    (local $i i32)
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $put_byte (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l))))

  ;; Append doc[from..to] to the output.
  (func $put_range (param $from i32) (param $to i32)
    (local $i i32)
    (local.set $i (local.get $from))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $to)))
        (call $put_byte (call $doc_at (local.get $i)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l))))

  ;; Append the value of attribute `name` in the start tag at `open`.
  (func $put_attr (param $open i32) (param $np i32) (param $nl i32)
    (local $i i32) (local $end i32) (local $from i32)
    (local.set $end (call $find_char (i32.const 62) (local.get $open)))
    (local.set $i (local.get $open))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $end)))
        (if (i32.eq (call $doc_at (local.get $i)) (i32.const 32))
          (then
            (if (call $starts_at (i32.add (local.get $i) (i32.const 1)) (local.get $np) (local.get $nl))
              (then
                (if (call $starts_at (i32.add (i32.add (local.get $i) (i32.const 1)) (local.get $nl)) (i32.const 328) (i32.const 2))
                  (then
                    (local.set $from (i32.add (i32.add (local.get $i) (i32.const 3)) (local.get $nl)))
                    (call $put_range (local.get $from) (call $find_char (i32.const 34) (local.get $from)))
                    (return)))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l))))

  ;; Append the text between the start tag at `open` and the next '<'.
  (func $put_inner (param $open i32)
    (local $from i32)
    (local.set $from (i32.add (call $find_char (i32.const 62) (local.get $open)) (i32.const 1)))
    (call $put_range (local.get $from) (call $find_char (i32.const 60) (local.get $from))))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $len i32) (local $item i32) (local $p i32)
    ;; read rsc/test3.xml into the document area
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 13) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (i32.const 4096) (local.get $len)))
        (i32.store (i32.const 4) (i32.sub (i32.const 12000) (local.get $len)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (local.set $len (i32.add (local.get $len) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))
    (global.set $doc_len (local.get $len))

    ;; //item[1]: the first item
    (call $put_mem (i32.const 336) (i32.const 28))
    (local.set $item (call $find_open (i32.const 288) (i32.const 4) (i32.const 0)))
    (call $put_attr (local.get $item) (i32.const 312) (i32.const 3))
    (call $put_mem (i32.const 384) (i32.const 13))
    (call $put_attr (local.get $item) (i32.const 320) (i32.const 5))
    (call $put_mem (i32.const 452) (i32.const 1))

    ;; //price/text()
    (call $put_mem (i32.const 400) (i32.const 31))
    (local.set $p (call $find_open (i32.const 296) (i32.const 5) (i32.const 0)))
    (block $pd
      (loop $pl
        (br_if $pd (i32.lt_s (local.get $p) (i32.const 0)))
        (call $put_inner (local.get $p))
        (call $put_mem (i32.const 448) (i32.const 2))
        (local.set $p (call $find_open (i32.const 296) (i32.const 5) (i32.add (local.get $p) (i32.const 1))))
        (br $pl)))
    (call $put_mem (i32.const 452) (i32.const 1))

    ;; //name
    (call $put_mem (i32.const 464) (i32.const 41))
    (local.set $p (call $find_open (i32.const 304) (i32.const 4) (i32.const 0)))
    (block $nd
      (loop $nl
        (br_if $nd (i32.lt_s (local.get $p) (i32.const 0)))
        (call $put_mem (i32.const 448) (i32.const 2))
        (call $put_inner (local.get $p))
        (call $put_mem (i32.const 452) (i32.const 1))
        (local.set $p (call $find_open (i32.const 304) (i32.const 4) (i32.add (local.get $p) (i32.const 1))))
        (br $nl)))

    ;; flush
    (i32.store (i32.const 0) (i32.const 16384))
    (i32.store (i32.const 4) (global.get $out_len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))
)
