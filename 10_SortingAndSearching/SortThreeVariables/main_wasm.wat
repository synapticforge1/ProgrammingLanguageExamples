;; Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  (global $out (mut i32) (i32.const 4096))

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

  ;; write the len bytes at ptr to the output buffer
  (func $put_str (param $ptr i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; text constants
  (data (i32.const 2000) "lions, tigers, and")            ;; 2000, 18 bytes
  (data (i32.const 2018) "bears, oh my!")                  ;; 2018, 13 bytes
  (data (i32.const 2031) "(from the \22Wizard of OZ\22)") ;; 2031, 25 bytes
  (data (i32.const 2100) "Before: x = ")                   ;; 12 bytes
  (data (i32.const 2120) "After:  x = ")                   ;; 12 bytes
  (data (i32.const 2140) "; y = ")                         ;; 6 bytes
  (data (i32.const 2150) "; z = ")                         ;; 6 bytes
  ;; string variables as (ptr, len) pairs at 1024: x y z
  (data (i32.const 1024) "\d0\07\00\00" "\12\00\00\00"  "\e2\07\00\00" "\0d\00\00\00"  "\ef\07\00\00" "\19\00\00\00")
  ;; integer variables at 1100: 77444 -12 0
  (data (i32.const 1100) "\84\2e\01\00" "\f4\ff\ff\ff" "\00\00\00\00")

  (func $ld (param $a i32) (result i32) (i32.load (local.get $a)))

  ;; strings: compare (ptr,len) at addresses a and b; returns >0 when a > b
  (func $strcmp (param $a i32) (param $b i32) (result i32)
    (local $pa i32) (local $la i32) (local $pb i32) (local $lb i32) (local $i i32) (local $ca i32) (local $cb i32)
    (local.set $pa (i32.load (local.get $a)))
    (local.set $la (i32.load offset=4 (local.get $a)))
    (local.set $pb (i32.load (local.get $b)))
    (local.set $lb (i32.load offset=4 (local.get $b)))
    (block $done
      (loop $next
        (br_if $done (i32.or (i32.ge_u (local.get $i) (local.get $la)) (i32.ge_u (local.get $i) (local.get $lb))))
        (local.set $ca (i32.load8_u (i32.add (local.get $pa) (local.get $i))))
        (local.set $cb (i32.load8_u (i32.add (local.get $pb) (local.get $i))))
        (if (i32.ne (local.get $ca) (local.get $cb))
          (then (return (i32.sub (local.get $ca) (local.get $cb)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.sub (local.get $la) (local.get $lb)))

  ;; swap the 8-byte records at a and b
  (func $swap8 (param $a i32) (param $b i32) (local $t i64)
    (local.set $t (i64.load (local.get $a)))
    (i64.store (local.get $a) (i64.load (local.get $b)))
    (i64.store (local.get $b) (local.get $t)))

  ;; swap the i32 at a and b
  (func $swap4 (param $a i32) (param $b i32) (local $t i32)
    (local.set $t (i32.load (local.get $a)))
    (i32.store (local.get $a) (i32.load (local.get $b)))
    (i32.store (local.get $b) (local.get $t)))

  ;; compare-and-swap network on three variables
  (func $sort3_str
    (if (i32.gt_s (call $strcmp (i32.const 1024) (i32.const 1032)) (i32.const 0))
      (then (call $swap8 (i32.const 1024) (i32.const 1032))))
    (if (i32.gt_s (call $strcmp (i32.const 1032) (i32.const 1040)) (i32.const 0))
      (then (call $swap8 (i32.const 1032) (i32.const 1040))))
    (if (i32.gt_s (call $strcmp (i32.const 1024) (i32.const 1032)) (i32.const 0))
      (then (call $swap8 (i32.const 1024) (i32.const 1032)))))

  (func $sort3_int
    (if (i32.gt_s (i32.load (i32.const 1100)) (i32.load (i32.const 1104)))
      (then (call $swap4 (i32.const 1100) (i32.const 1104))))
    (if (i32.gt_s (i32.load (i32.const 1104)) (i32.load (i32.const 1108)))
      (then (call $swap4 (i32.const 1104) (i32.const 1108))))
    (if (i32.gt_s (i32.load (i32.const 1100)) (i32.load (i32.const 1104)))
      (then (call $swap4 (i32.const 1100) (i32.const 1104)))))

  (func $put_rec (param $a i32)
    (call $put_str (i32.load (local.get $a)) (i32.load offset=4 (local.get $a))))

  ;; print a line: prefix (12 bytes at $pre) then x; y; z
  (func $line_str (param $pre i32)
    (call $put_str (local.get $pre) (i32.const 12))
    (call $put_rec (i32.const 1024))
    (call $put_str (i32.const 2140) (i32.const 6))
    (call $put_rec (i32.const 1032))
    (call $put_str (i32.const 2150) (i32.const 6))
    (call $put_rec (i32.const 1040))
    (call $putc (i32.const 10)))

  (func $line_int (param $pre i32)
    (call $put_str (local.get $pre) (i32.const 12))
    (call $put_int (i32.load (i32.const 1100)))
    (call $put_str (i32.const 2140) (i32.const 6))
    (call $put_int (i32.load (i32.const 1104)))
    (call $put_str (i32.const 2150) (i32.const 6))
    (call $put_int (i32.load (i32.const 1108)))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $line_str (i32.const 2100))
    (call $sort3_str)
    (call $line_str (i32.const 2120))
    (call $line_int (i32.const 2100))
    (call $sort3_int)
    (call $line_int (i32.const 2120))
    (call $flush)))
