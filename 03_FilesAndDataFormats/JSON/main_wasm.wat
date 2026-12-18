;; Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
;; Written for this collection from main_c.c (WebAssembly has no JSON library, so a small parser and writer are hand-made; strings are kept as raw text, so escapes are copied unchanged). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. A JSON value is a 32-byte node in linear memory:
;;   +0 type (0 null, 1 bool, 2 int, 3 string, 4 array, 5 object)  +4 int value or string pointer  +8 string length
;;   +12 first child  +16 next sibling  +20 key pointer  +24 key length (a member of an object)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)

  (data (i32.const 1024) "blue")
  (data (i32.const 1032) "ocean")
  (data (i32.const 1040) "water")
  (data (i32.const 1048) "foo")
  (data (i32.const 1056) "bar")
  (data (i32.const 1064) "foo = ")
  (data (i32.const 1072) "bar = ")
  (data (i32.const 1080) "null")
  (data (i32.const 1088) "true")
  (data (i32.const 1096) "false")
  ;; the JSON text to load: { "foo": 1, "bar": [10, "apples"] }
  (data (i32.const 1104) "{ \22foo\22: 1, \22bar\22: [10, \22apples\22] }")

  (global $out (mut i32) (i32.const 0))       ;; bytes in the output buffer (at 4096)
  (global $heap (mut i32) (i32.const 16384))  ;; next free node
  (global $p (mut i32) (i32.const 0))         ;; parse position
  (global $sptr (mut i32) (i32.const 0))      ;; last string parsed
  (global $slen (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 4096) (global.get $out)) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $ptr i32) (param $len i32)
    (local $i i32)
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l))))

  (func $put_int (param $n i32)
    (if (i32.lt_s (local.get $n) (i32.const 0))
      (then
        (call $putc (i32.const 45))
        (local.set $n (i32.sub (i32.const 0) (local.get $n)))))
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (global.get $out))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 0)))

  ;; ---- building values ----
  (func $new_node (param $type i32) (result i32)
    (local $n i32)
    (local.set $n (global.get $heap))
    (global.set $heap (i32.add (global.get $heap) (i32.const 32)))
    (i32.store (local.get $n) (local.get $type))
    (local.get $n))

  (func $make_int (param $v i32) (result i32)
    (local $n i32)
    (local.set $n (call $new_node (i32.const 2)))
    (i32.store offset=4 (local.get $n) (local.get $v))
    (local.get $n))

  (func $make_str (param $ptr i32) (param $len i32) (result i32)
    (local $n i32)
    (local.set $n (call $new_node (i32.const 3)))
    (i32.store offset=4 (local.get $n) (local.get $ptr))
    (i32.store offset=8 (local.get $n) (local.get $len))
    (local.get $n))

  (func $set_key (param $n i32) (param $ptr i32) (param $len i32)
    (i32.store offset=20 (local.get $n) (local.get $ptr))
    (i32.store offset=24 (local.get $n) (local.get $len)))

  (func $append (param $parent i32) (param $child i32)
    (local $c i32)
    (local.set $c (i32.load offset=12 (local.get $parent)))
    (if (i32.eqz (local.get $c))
      (then (i32.store offset=12 (local.get $parent) (local.get $child)))
      (else
        (block $done
          (loop $l
            (br_if $done (i32.eqz (i32.load offset=16 (local.get $c))))
            (local.set $c (i32.load offset=16 (local.get $c)))
            (br $l)))
        (i32.store offset=16 (local.get $c) (local.get $child)))))

  ;; the member of an object with the given key, or 0
  (func $get (param $obj i32) (param $kp i32) (param $kl i32) (result i32)
    (local $c i32)
    (local $i i32)
    (local $same i32)
    (local.set $c (i32.load offset=12 (local.get $obj)))
    (block $notfound
      (loop $next
        (br_if $notfound (i32.eqz (local.get $c)))
        (if (i32.eq (i32.load offset=24 (local.get $c)) (local.get $kl))
          (then
            (local.set $same (i32.const 1))
            (local.set $i (i32.const 0))
            (block $d
              (loop $cmp
                (br_if $d (i32.ge_u (local.get $i) (local.get $kl)))
                (if (i32.ne (i32.load8_u (i32.add (i32.load offset=20 (local.get $c)) (local.get $i)))
                            (i32.load8_u (i32.add (local.get $kp) (local.get $i))))
                  (then
                    (local.set $same (i32.const 0))
                    (br $d)))
                (local.set $i (i32.add (local.get $i) (i32.const 1)))
                (br $cmp)))
            (if (local.get $same) (then (return (local.get $c))))))
        (local.set $c (i32.load offset=16 (local.get $c)))
        (br $next)))
    (i32.const 0))

  ;; ---- parsing ----
  (func $ws
    (local $c i32)
    (block $done
      (loop $l
        (local.set $c (i32.load8_u (global.get $p)))
        (br_if $done (i32.eqz (i32.or
          (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 10)))
          (i32.or (i32.eq (local.get $c) (i32.const 13)) (i32.eq (local.get $c) (i32.const 9))))))
        (global.set $p (i32.add (global.get $p) (i32.const 1)))
        (br $l))))

  ;; $p is at the opening quote; leaves the raw text between the quotes in $sptr/$slen
  (func $parse_string
    (global.set $p (i32.add (global.get $p) (i32.const 1)))
    (global.set $sptr (global.get $p))
    (block $done
      (loop $l
        (br_if $done (i32.eq (i32.load8_u (global.get $p)) (i32.const 34)))
        (if (i32.eq (i32.load8_u (global.get $p)) (i32.const 92))
          (then (global.set $p (i32.add (global.get $p) (i32.const 1)))))
        (global.set $p (i32.add (global.get $p) (i32.const 1)))
        (br $l)))
    (global.set $slen (i32.sub (global.get $p) (global.get $sptr)))
    (global.set $p (i32.add (global.get $p) (i32.const 1))))

  (func $parse_value (result i32)
    (local $c i32)
    (local $n i32)
    (local $child i32)
    (local $kp i32)
    (local $kl i32)
    (local $neg i32)
    (local $v i32)
    (call $ws)
    (local.set $c (i32.load8_u (global.get $p)))
    ;; object
    (if (i32.eq (local.get $c) (i32.const 123))
      (then
        (local.set $n (call $new_node (i32.const 5)))
        (global.set $p (i32.add (global.get $p) (i32.const 1)))
        (call $ws)
        (if (i32.eq (i32.load8_u (global.get $p)) (i32.const 125))
          (then
            (global.set $p (i32.add (global.get $p) (i32.const 1)))
            (return (local.get $n))))
        (loop $members
          (call $ws)
          (call $parse_string)
          (local.set $kp (global.get $sptr))
          (local.set $kl (global.get $slen))
          (call $ws)
          (global.set $p (i32.add (global.get $p) (i32.const 1)))  ;; ':'
          (local.set $child (call $parse_value))
          (call $set_key (local.get $child) (local.get $kp) (local.get $kl))
          (call $append (local.get $n) (local.get $child))
          (call $ws)
          (local.set $c (i32.load8_u (global.get $p)))
          (global.set $p (i32.add (global.get $p) (i32.const 1)))
          (br_if $members (i32.eq (local.get $c) (i32.const 44))))
        (return (local.get $n))))
    ;; array
    (if (i32.eq (local.get $c) (i32.const 91))
      (then
        (local.set $n (call $new_node (i32.const 4)))
        (global.set $p (i32.add (global.get $p) (i32.const 1)))
        (call $ws)
        (if (i32.eq (i32.load8_u (global.get $p)) (i32.const 93))
          (then
            (global.set $p (i32.add (global.get $p) (i32.const 1)))
            (return (local.get $n))))
        (loop $elements
          (call $append (local.get $n) (call $parse_value))
          (call $ws)
          (local.set $c (i32.load8_u (global.get $p)))
          (global.set $p (i32.add (global.get $p) (i32.const 1)))
          (br_if $elements (i32.eq (local.get $c) (i32.const 44))))
        (return (local.get $n))))
    ;; string
    (if (i32.eq (local.get $c) (i32.const 34))
      (then
        (call $parse_string)
        (return (call $make_str (global.get $sptr) (global.get $slen)))))
    ;; true, false, null
    (if (i32.eq (local.get $c) (i32.const 116))
      (then
        (global.set $p (i32.add (global.get $p) (i32.const 4)))
        (local.set $n (call $new_node (i32.const 1)))
        (i32.store offset=4 (local.get $n) (i32.const 1))
        (return (local.get $n))))
    (if (i32.eq (local.get $c) (i32.const 102))
      (then
        (global.set $p (i32.add (global.get $p) (i32.const 5)))
        (return (call $new_node (i32.const 1)))))
    (if (i32.eq (local.get $c) (i32.const 110))
      (then
        (global.set $p (i32.add (global.get $p) (i32.const 4)))
        (return (call $new_node (i32.const 0)))))
    ;; integer
    (if (i32.eq (local.get $c) (i32.const 45))
      (then
        (local.set $neg (i32.const 1))
        (global.set $p (i32.add (global.get $p) (i32.const 1)))))
    (block $done
      (loop $digits
        (local.set $c (i32.load8_u (global.get $p)))
        (br_if $done (i32.or (i32.lt_u (local.get $c) (i32.const 48)) (i32.gt_u (local.get $c) (i32.const 57))))
        (local.set $v (i32.add (i32.mul (local.get $v) (i32.const 10)) (i32.sub (local.get $c) (i32.const 48))))
        (global.set $p (i32.add (global.get $p) (i32.const 1)))
        (br $digits)))
    (if (local.get $neg) (then (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
    (call $make_int (local.get $v)))

  ;; ---- writing ----
  (func $write (param $n i32)
    (local $type i32)
    (local $c i32)
    (local.set $type (i32.load (local.get $n)))
    (if (i32.eqz (local.get $type)) (then (call $put_str (i32.const 1080) (i32.const 4)) (return)))
    (if (i32.eq (local.get $type) (i32.const 1))
      (then
        (if (i32.load offset=4 (local.get $n))
          (then (call $put_str (i32.const 1088) (i32.const 4)))
          (else (call $put_str (i32.const 1096) (i32.const 5))))
        (return)))
    (if (i32.eq (local.get $type) (i32.const 2))
      (then (call $put_int (i32.load offset=4 (local.get $n))) (return)))
    (if (i32.eq (local.get $type) (i32.const 3))
      (then
        (call $putc (i32.const 34))
        (call $put_str (i32.load offset=4 (local.get $n)) (i32.load offset=8 (local.get $n)))
        (call $putc (i32.const 34))
        (return)))
    ;; array (4) or object (5)
    (call $putc (select (i32.const 123) (i32.const 91) (i32.eq (local.get $type) (i32.const 5))))
    (local.set $c (i32.load offset=12 (local.get $n)))
    (block $done
      (loop $each
        (br_if $done (i32.eqz (local.get $c)))
        (if (i32.ne (local.get $c) (i32.load offset=12 (local.get $n)))
          (then (call $putc (i32.const 44))))
        (if (i32.eq (local.get $type) (i32.const 5))
          (then
            (call $putc (i32.const 34))
            (call $put_str (i32.load offset=20 (local.get $c)) (i32.load offset=24 (local.get $c)))
            (call $putc (i32.const 34))
            (call $putc (i32.const 58))))
        (call $write (local.get $c))
        (local.set $c (i32.load offset=16 (local.get $c)))
        (br $each)))
    (call $putc (select (i32.const 125) (i32.const 93) (i32.eq (local.get $type) (i32.const 5)))))

  (func $main (export "_start")
    (local $sample i32)
    (local $blue i32)
    (local $ocean i32)
    (local $data i32)
    ;; build a new data structure and serialize it
    (local.set $sample (call $new_node (i32.const 5)))
    (local.set $blue (call $new_node (i32.const 4)))
    (call $append (local.get $blue) (call $make_int (i32.const 1)))
    (call $append (local.get $blue) (call $make_int (i32.const 2)))
    (call $set_key (local.get $blue) (i32.const 1024) (i32.const 4))
    (call $append (local.get $sample) (local.get $blue))
    (local.set $ocean (call $make_str (i32.const 1040) (i32.const 5)))
    (call $set_key (local.get $ocean) (i32.const 1032) (i32.const 5))
    (call $append (local.get $sample) (local.get $ocean))
    (call $write (local.get $sample))
    (call $putc (i32.const 10))
    ;; load a JSON string into the data structure
    (global.set $p (i32.const 1104))
    (local.set $data (call $parse_value))
    (call $put_str (i32.const 1064) (i32.const 6))
    (call $put_int (i32.load offset=4 (call $get (local.get $data) (i32.const 1048) (i32.const 3))))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 1072) (i32.const 6))
    (call $write (call $get (local.get $data) (i32.const 1056) (i32.const 3)))
    (call $putc (i32.const 10))
    (call $flush))
)
