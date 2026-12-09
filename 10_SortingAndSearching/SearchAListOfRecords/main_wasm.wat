;; Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. fixed data
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  ;; records: 32-byte slots = 24-byte NUL-padded name + f64 population
  (data (i32.const 1024)
    ;; Lagos 21
    "\4c\61\67\6f\73\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\35\40"
    ;; Cairo 15.2
    "\43\61\69\72\6f\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\66\66\66\66\66\66\2e\40"
    ;; Kinshasa-Brazzaville 11.3
    "\4b\69\6e\73\68\61\73\61\2d\42\72\61\7a\7a\61\76\69\6c\6c\65\00\00\00\00\9a\99\99\99\99\99\26\40"
    ;; Greater Johannesburg 7.55
    "\47\72\65\61\74\65\72\20\4a\6f\68\61\6e\6e\65\73\62\75\72\67\00\00\00\00\33\33\33\33\33\33\1e\40"
    ;; Mogadishu 5.85
    "\4d\6f\67\61\64\69\73\68\75\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\66\66\66\66\66\66\17\40"
    ;; Khartoum-Omdurman 4.98
    "\4b\68\61\72\74\6f\75\6d\2d\4f\6d\64\75\72\6d\61\6e\00\00\00\00\00\00\00\ec\51\b8\1e\85\eb\13\40"
    ;; Dar Es Salaam 4.7
    "\44\61\72\20\45\73\20\53\61\6c\61\61\6d\00\00\00\00\00\00\00\00\00\00\00\cd\cc\cc\cc\cc\cc\12\40"
    ;; Alexandria 4.58
    "\41\6c\65\78\61\6e\64\72\69\61\00\00\00\00\00\00\00\00\00\00\00\00\00\00\52\b8\1e\85\eb\51\12\40"
    ;; Abidjan 4.4
    "\41\62\69\64\6a\61\6e\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\9a\99\99\99\99\99\11\40"
    ;; Casablanca 3.98
    "\43\61\73\61\62\6c\61\6e\63\61\00\00\00\00\00\00\00\00\00\00\00\00\00\00\d7\a3\70\3d\0a\d7\0f\40")
  (data (i32.const 2048) "Dar Es Salaam\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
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

  ;; print a NUL-terminated string
  (func $put_str (param $s i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $s))))
        (call $putc (i32.load8_u (local.get $s)))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $next))))

  ;; 1 if the two NUL-terminated strings are equal
  (func $streq (param $a i32) (param $b i32) (result i32)
    (block $ne
      (loop $next
        (br_if $ne (i32.ne (i32.load8_u (local.get $a)) (i32.load8_u (local.get $b))))
        (if (i32.eqz (i32.load8_u (local.get $a))) (then (return (i32.const 1))))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (local.set $b (i32.add (local.get $b) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; print a non-negative f64 with up to 2 decimals, trailing zeros trimmed
  (func $put_f64 (param $v f64) (local $n i32)
    (local.set $n (i32.trunc_f64_s (f64.nearest (f64.mul (local.get $v) (f64.const 100)))))
    (call $put_int (i32.div_u (local.get $n) (i32.const 100)))
    (if (i32.rem_u (local.get $n) (i32.const 100))
      (then
        (call $putc (i32.const 46)) ;; '.'
        (call $putc (i32.add (i32.const 48) (i32.div_u (i32.rem_u (local.get $n) (i32.const 100)) (i32.const 10))))
        (if (i32.rem_u (local.get $n) (i32.const 10))
          (then (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $name (param $i i32) (result i32) (i32.add (i32.const 1024) (i32.mul (local.get $i) (i32.const 32))))
  (func $pop (param $i i32) (result f64) (f64.load (i32.add (call $name (local.get $i)) (i32.const 24))))

  (func (export "_start") (local $i i32)
    ;; 1. index of "Dar Es Salaam"
    (block $d1 (loop $l1
      (br_if $d1 (i32.ge_s (local.get $i) (i32.const 10)))
      (if (call $streq (call $name (local.get $i)) (i32.const 2048))
        (then (call $put_int (local.get $i)) (call $putc (i32.const 10)) (br $d1)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l1)))
    ;; 2. first name with population < 5
    (local.set $i (i32.const 0))
    (block $d2 (loop $l2
      (br_if $d2 (i32.ge_s (local.get $i) (i32.const 10)))
      (if (f64.lt (call $pop (local.get $i)) (f64.const 5))
        (then (call $put_str (call $name (local.get $i))) (call $putc (i32.const 10)) (br $d2)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l2)))
    ;; 3. first population where the name starts with 'A'
    (local.set $i (i32.const 0))
    (block $d3 (loop $l3
      (br_if $d3 (i32.ge_s (local.get $i) (i32.const 10)))
      (if (i32.eq (i32.load8_u (call $name (local.get $i))) (i32.const 65))
        (then (call $put_f64 (call $pop (local.get $i))) (call $putc (i32.const 10)) (br $d3)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l3)))
    (call $flush)))
