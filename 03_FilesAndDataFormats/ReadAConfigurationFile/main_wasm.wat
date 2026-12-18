;; Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/rosetta.conf from the preopened directory "." and parses it by
;; hand (five known keys in fixed slots; an order list keeps the first-seen order, like the Python dict):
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

  ;; Memory layout: 0..7 iovec, 8..11 count result, 12..15 opened fd, 256.. constant strings,
  ;; 600.. name table (ptr,len per slot), 1024.. value table (ptr,len per slot), 1100.. order list, 1120.. seen flags,
  ;; 4096.. the file text (up to 15000 bytes), 20000.. the formatted Other Family list
  (memory (export "memory") 1)
  (data (i32.const 256) "rsc/rosetta.conf")
  (data (i32.const 288) "\0a")
  (data (i32.const 320) "FULLNAME")
  (data (i32.const 336) "FAVOURITEFRUIT")
  (data (i32.const 352) "NEEDSPEELING")
  (data (i32.const 368) "SEEDSREMOVED")
  (data (i32.const 384) "OTHERFAMILY")
  (data (i32.const 400) "Needs Peeling")
  (data (i32.const 416) "Full Name")
  (data (i32.const 432) "Favorite Fruit")
  (data (i32.const 448) "Seeds Removed")
  (data (i32.const 464) "Other Family")
  (data (i32.const 480) "true")
  (data (i32.const 496) ":\0a")
  (data (i32.const 512) "\0a\0a")
  (data (i32.const 528) "Encountered unexpected key ")
  (data (i32.const 560) "=")
  ;; name table: slot 0 Needs Peeling, 1 Full Name, 2 Favorite Fruit, 3 Seeds Removed, 4 Other Family
  (data (i32.const 600) "\90\01\00\00\0d\00\00\00\a0\01\00\00\09\00\00\00\b0\01\00\00\0e\00\00\00\c0\01\00\00\0d\00\00\00\d0\01\00\00\0c\00\00\00")

  (global $nord (mut i32) (i32.const 0))

  (func $put (param $p i32) (param $n i32)
    (i32.store (i32.const 0) (local.get $p))
    (i32.store (i32.const 4) (local.get $n))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func $is_ws (param $c i32) (result i32)
    (i32.or
      (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 9)))
      (i32.eq (local.get $c) (i32.const 13))))

  ;; first position in [p, e) that is not a space, tab or CR
  (func $ltrim (param $p i32) (param $e i32) (result i32)
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $p) (local.get $e)))
        (br_if $done (i32.eqz (call $is_ws (i32.load8_u (local.get $p)))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $l)))
    (local.get $p))

  ;; end of [s, e) without trailing spaces, tabs and CRs
  (func $rtrim (param $s i32) (param $e i32) (result i32)
    (block $done
      (loop $l
        (br_if $done (i32.le_u (local.get $e) (local.get $s)))
        (br_if $done (i32.eqz (call $is_ws (i32.load8_u (i32.sub (local.get $e) (i32.const 1))))))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (br $l)))
    (local.get $e))

  (func $eq (param $a i32) (param $an i32) (param $b i32) (param $bn i32) (result i32)
    (local $i i32)
    (if (i32.ne (local.get $an) (local.get $bn)) (then (return (i32.const 0))))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $an)))
        (if (i32.ne (i32.load8_u (i32.add (local.get $a) (local.get $i)))
                    (i32.load8_u (i32.add (local.get $b) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
    (i32.const 1))

  ;; store a slot's value; the first store of a slot appends it to the order list
  (func $set (param $slot i32) (param $p i32) (param $n i32)
    (i32.store (i32.add (i32.const 1024) (i32.mul (local.get $slot) (i32.const 8))) (local.get $p))
    (i32.store (i32.add (i32.const 1028) (i32.mul (local.get $slot) (i32.const 8))) (local.get $n))
    (if (i32.eqz (i32.load8_u (i32.add (i32.const 1120) (local.get $slot))))
      (then
        (i32.store8 (i32.add (i32.const 1120) (local.get $slot)) (i32.const 1))
        (i32.store8 (i32.add (i32.const 1100) (global.get $nord)) (local.get $slot))
        (global.set $nord (i32.add (global.get $nord) (i32.const 1))))))

  ;; write "['a', 'b']" for the comma-separated text [vs, ve) at 20000; returns its length
  (func $fmt_list (param $vs i32) (param $ve i32) (result i32)
    (local $out i32) (local $cur i32) (local $ie i32) (local $a i32) (local $b i32) (local $first i32)
    (local.set $out (i32.const 20000))
    (i32.store8 (local.get $out) (i32.const 91))
    (local.set $out (i32.add (local.get $out) (i32.const 1)))
    (local.set $cur (local.get $vs))
    (local.set $first (i32.const 1))
    (block $done
      (loop $items
        (local.set $ie (local.get $cur))
        (block $found
          (loop $scan
            (br_if $found (i32.ge_u (local.get $ie) (local.get $ve)))
            (br_if $found (i32.eq (i32.load8_u (local.get $ie)) (i32.const 44)))
            (local.set $ie (i32.add (local.get $ie) (i32.const 1)))
            (br $scan)))
        (local.set $a (call $ltrim (local.get $cur) (local.get $ie)))
        (local.set $b (call $rtrim (local.get $a) (local.get $ie)))
        (if (i32.eqz (local.get $first))
          (then
            (i32.store8 (local.get $out) (i32.const 44))
            (i32.store8 (i32.add (local.get $out) (i32.const 1)) (i32.const 32))
            (local.set $out (i32.add (local.get $out) (i32.const 2)))))
        (local.set $first (i32.const 0))
        (i32.store8 (local.get $out) (i32.const 39))
        (local.set $out (i32.add (local.get $out) (i32.const 1)))
        (block $copied
          (loop $copy
            (br_if $copied (i32.ge_u (local.get $a) (local.get $b)))
            (i32.store8 (local.get $out) (i32.load8_u (local.get $a)))
            (local.set $out (i32.add (local.get $out) (i32.const 1)))
            (local.set $a (i32.add (local.get $a) (i32.const 1)))
            (br $copy)))
        (i32.store8 (local.get $out) (i32.const 39))
        (local.set $out (i32.add (local.get $out) (i32.const 1)))
        (br_if $done (i32.ge_u (local.get $ie) (local.get $ve)))
        (local.set $cur (i32.add (local.get $ie) (i32.const 1)))
        (br $items)))
    (i32.store8 (local.get $out) (i32.const 93))
    (local.set $out (i32.add (local.get $out) (i32.const 1)))
    (i32.sub (local.get $out) (i32.const 20000)))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $len i32)
    (local $pos i32) (local $end i32) (local $le i32) (local $ls i32) (local $te i32) (local $c i32)
    (local $ke i32) (local $vs i32) (local $ve i32) (local $i i32) (local $s i32)

    ;; read the file into 4096..
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 16) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (i32.const 4096) (local.get $len)))
        (i32.store (i32.const 4) (i32.sub (i32.const 15000) (local.get $len)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (local.set $len (i32.add (local.get $len) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))

    ;; Needs Peeling starts out "true"
    (call $set (i32.const 0) (i32.const 480) (i32.const 4))

    (local.set $pos (i32.const 4096))
    (local.set $end (i32.add (i32.const 4096) (local.get $len)))
    (block $alldone
      (loop $lines
        (br_if $alldone (i32.ge_u (local.get $pos) (local.get $end)))
        ;; the line is [pos, le)
        (local.set $le (local.get $pos))
        (block $f
          (loop $scan
            (br_if $f (i32.ge_u (local.get $le) (local.get $end)))
            (br_if $f (i32.eq (i32.load8_u (local.get $le)) (i32.const 10)))
            (local.set $le (i32.add (local.get $le) (i32.const 1)))
            (br $scan)))
        (local.set $ls (call $ltrim (local.get $pos) (local.get $le)))
        (local.set $te (call $rtrim (local.get $ls) (local.get $le)))
        (local.set $pos (i32.add (local.get $le) (i32.const 1)))
        (if (i32.lt_u (local.get $ls) (local.get $te))
          (then
            (local.set $c (i32.load8_u (local.get $ls)))
            (if (i32.and (i32.ne (local.get $c) (i32.const 35)) (i32.ne (local.get $c) (i32.const 59)))
              (then
                ;; key is [ls, ke), value is [vs, ve) after the first space
                (local.set $ke (local.get $ls))
                (block $sp
                  (loop $find
                    (br_if $sp (i32.ge_u (local.get $ke) (local.get $te)))
                    (br_if $sp (i32.eq (i32.load8_u (local.get $ke)) (i32.const 32)))
                    (local.set $ke (i32.add (local.get $ke) (i32.const 1)))
                    (br $find)))
                (local.set $ve (local.get $te))
                (if (i32.lt_u (local.get $ke) (local.get $te))
                  (then (local.set $vs (i32.add (local.get $ke) (i32.const 1))))
                  (else (local.set $vs (local.get $te))))
                (if (call $eq (local.get $ls) (i32.sub (local.get $ke) (local.get $ls)) (i32.const 320) (i32.const 8))
                  (then (call $set (i32.const 1) (local.get $vs) (i32.sub (local.get $ve) (local.get $vs))))
                  (else (if (call $eq (local.get $ls) (i32.sub (local.get $ke) (local.get $ls)) (i32.const 336) (i32.const 14))
                    (then (call $set (i32.const 2) (local.get $vs) (i32.sub (local.get $ve) (local.get $vs))))
                    (else (if (call $eq (local.get $ls) (i32.sub (local.get $ke) (local.get $ls)) (i32.const 352) (i32.const 12))
                      (then (call $set (i32.const 0) (local.get $vs) (i32.sub (local.get $ve) (local.get $vs))))
                      (else (if (call $eq (local.get $ls) (i32.sub (local.get $ke) (local.get $ls)) (i32.const 368) (i32.const 12))
                        (then (call $set (i32.const 3) (local.get $vs) (i32.sub (local.get $ve) (local.get $vs))))
                        (else (if (call $eq (local.get $ls) (i32.sub (local.get $ke) (local.get $ls)) (i32.const 384) (i32.const 11))
                          (then (call $set (i32.const 4) (i32.const 20000) (call $fmt_list (local.get $vs) (local.get $ve))))
                          (else
                            (call $put (i32.const 528) (i32.const 27))
                            (call $put (local.get $ls) (i32.sub (local.get $ke) (local.get $ls)))
                            (call $put (i32.const 560) (i32.const 1))
                            (call $put (local.get $vs) (i32.sub (local.get $ve) (local.get $vs)))
                            (call $put (i32.const 288) (i32.const 1))))))))))))))))
        (br $lines)))

    ;; print each value in first-seen order: "Name:", the value, a blank line
    (block $out
      (loop $print
        (br_if $out (i32.ge_u (local.get $i) (global.get $nord)))
        (local.set $s (i32.load8_u (i32.add (i32.const 1100) (local.get $i))))
        (call $put (i32.load (i32.add (i32.const 600) (i32.mul (local.get $s) (i32.const 8))))
                   (i32.load (i32.add (i32.const 604) (i32.mul (local.get $s) (i32.const 8)))))
        (call $put (i32.const 496) (i32.const 2))
        (call $put (i32.load (i32.add (i32.const 1024) (i32.mul (local.get $s) (i32.const 8))))
                   (i32.load (i32.add (i32.const 1028) (i32.mul (local.get $s) (i32.const 8)))))
        (call $put (i32.const 512) (i32.const 2))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $print))))
)
