;; Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no XML library and WASI preview 1 has none either: a small hand-written scanner walks the fixed XML
;; text in the data segment, finds every Student element and writes its Name attribute (decoding &#x..; references).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1100     "Student"               1120   "Name"
  ;;   2048..   the XML text            8192.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 8192))
  (global $xml i32 (i32.const 2048))

  (data (i32.const 1100) "Student")
  (data (i32.const 1120) "Name")
  (data (i32.const 2048)
    "<Students>\0a"
    "    <Student Name=\"April\" Gender=\"F\" DateOfBirth=\"1989-01-02\" />\0a"
    "    <Student Name=\"Bob\" Gender=\"M\"  DateOfBirth=\"1990-03-04\" />\0a"
    "    <Student Name=\"Chad\" Gender=\"M\"  DateOfBirth=\"1991-05-06\" />\0a"
    "    <Student Name=\"Dave\" Gender=\"M\"  DateOfBirth=\"1992-07-08\">\0a"
    "        <Pet Type=\"dog\" Name=\"Rover\" />\0a"
    "    </Student>\0a"
    "    <Student DateOfBirth=\"1993-09-10\" Gender=\"F\" Name=\"&#x00C9;mily\" />\0a"
    "</Students>\0a")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; write one code point as UTF-8
  (func $put_utf8 (param $cp i32)
    (if (i32.lt_u (local.get $cp) (i32.const 0x80))
      (then (call $putc (local.get $cp)))
      (else (if (i32.lt_u (local.get $cp) (i32.const 0x800))
        (then
          (call $putc (i32.or (i32.const 0xC0) (i32.shr_u (local.get $cp) (i32.const 6))))
          (call $putc (i32.or (i32.const 0x80) (i32.and (local.get $cp) (i32.const 0x3F)))))
        (else (if (i32.lt_u (local.get $cp) (i32.const 0x10000))
          (then
            (call $putc (i32.or (i32.const 0xE0) (i32.shr_u (local.get $cp) (i32.const 12))))
            (call $putc (i32.or (i32.const 0x80) (i32.and (i32.shr_u (local.get $cp) (i32.const 6)) (i32.const 0x3F))))
            (call $putc (i32.or (i32.const 0x80) (i32.and (local.get $cp) (i32.const 0x3F)))))
          (else
            (call $putc (i32.or (i32.const 0xF0) (i32.shr_u (local.get $cp) (i32.const 18))))
            (call $putc (i32.or (i32.const 0x80) (i32.and (i32.shr_u (local.get $cp) (i32.const 12)) (i32.const 0x3F))))
            (call $putc (i32.or (i32.const 0x80) (i32.and (i32.shr_u (local.get $cp) (i32.const 6)) (i32.const 0x3F))))
            (call $putc (i32.or (i32.const 0x80) (i32.and (local.get $cp) (i32.const 0x3F))))))))))) 

  ;; ---- character classes ----
  (func $is_space (param $c i32) (result i32)
    (i32.or (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 9)))
            (i32.or (i32.eq (local.get $c) (i32.const 10)) (i32.eq (local.get $c) (i32.const 13)))))

  (func $is_name (param $c i32) (result i32)
    (i32.or
      (i32.or
        (i32.lt_u (i32.sub (local.get $c) (i32.const 48)) (i32.const 10))
        (i32.lt_u (i32.sub (i32.or (local.get $c) (i32.const 32)) (i32.const 97)) (i32.const 26)))
      (i32.or
        (i32.or (i32.eq (local.get $c) (i32.const 95)) (i32.eq (local.get $c) (i32.const 58)))
        (i32.or (i32.eq (local.get $c) (i32.const 45)) (i32.eq (local.get $c) (i32.const 46))))))

  ;; compare n bytes at a with n bytes at b
  (func $memeq (param $a i32) (param $b i32) (param $n i32) (result i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.ne (i32.load8_u (i32.add (local.get $a) (local.get $i)))
                    (i32.load8_u (i32.add (local.get $b) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; write the attribute value at [vs, ve) with entities decoded, then a newline
  (func $emit (param $vs i32) (param $ve i32)
    (local $i i32) (local $c i32) (local $semi i32) (local $j i32) (local $cp i32) (local $d i32)
    (local.set $i (local.get $vs))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $ve)))
        (local.set $c (i32.load8_u (local.get $i)))
        (if (i32.eq (local.get $c) (i32.const 38)) ;; '&'
          (then
            (local.set $semi (i32.add (local.get $i) (i32.const 1)))
            (block $found
              (loop $scan
                (br_if $found (i32.ge_u (local.get $semi) (local.get $ve)))
                (br_if $found (i32.eq (i32.load8_u (local.get $semi)) (i32.const 59))) ;; ';'
                (local.set $semi (i32.add (local.get $semi) (i32.const 1)))
                (br $scan)))
            (if (i32.lt_u (local.get $semi) (local.get $ve))
              (then
                (local.set $d (i32.load8_u (i32.add (local.get $i) (i32.const 1))))
                (if (i32.eq (local.get $d) (i32.const 35)) ;; '#'
                  (then
                    (local.set $cp (i32.const 0))
                    (if (i32.eq (i32.load8_u (i32.add (local.get $i) (i32.const 2))) (i32.const 120)) ;; 'x'
                      (then
                        (local.set $j (i32.add (local.get $i) (i32.const 3)))
                        (block $hex_done
                          (loop $hex
                            (br_if $hex_done (i32.ge_u (local.get $j) (local.get $semi)))
                            (local.set $d (i32.load8_u (local.get $j)))
                            (local.set $d
                              (if (result i32) (i32.le_u (local.get $d) (i32.const 57))
                                (then (i32.sub (local.get $d) (i32.const 48)))
                                (else (i32.sub (i32.or (local.get $d) (i32.const 32)) (i32.const 87)))))
                            (local.set $cp (i32.add (i32.mul (local.get $cp) (i32.const 16)) (local.get $d)))
                            (local.set $j (i32.add (local.get $j) (i32.const 1)))
                            (br $hex))))
                      (else
                        (local.set $j (i32.add (local.get $i) (i32.const 2)))
                        (block $dec_done
                          (loop $dec
                            (br_if $dec_done (i32.ge_u (local.get $j) (local.get $semi)))
                            (local.set $cp (i32.add (i32.mul (local.get $cp) (i32.const 10))
                                                    (i32.sub (i32.load8_u (local.get $j)) (i32.const 48))))
                            (local.set $j (i32.add (local.get $j) (i32.const 1)))
                            (br $dec)))))
                    (call $put_utf8 (local.get $cp)))
                  (else
                    ;; named entity: amp, lt, gt, quot, apos
                    (if (i32.eq (local.get $d) (i32.const 97)) ;; 'a'
                      (then (call $putc (if (result i32) (i32.eq (i32.load8_u (i32.add (local.get $i) (i32.const 2))) (i32.const 109))
                                          (then (i32.const 38)) (else (i32.const 39)))))
                      (else (if (i32.eq (local.get $d) (i32.const 108)) (then (call $putc (i32.const 60)))
                      (else (if (i32.eq (local.get $d) (i32.const 103)) (then (call $putc (i32.const 62)))
                      (else (if (i32.eq (local.get $d) (i32.const 113)) (then (call $putc (i32.const 34)))))))))))) 
                (local.set $i (i32.add (local.get $semi) (i32.const 1)))
                (br $next)))))
        (call $putc (local.get $c))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10)))

  ;; ---- the scan ----
  (func $print_names (param $end i32)
    (local $p i32) (local $ns i32) (local $student i32) (local $an i32) (local $alen i32)
    (local $q i32) (local $vs i32) (local $c i32)
    (local.set $p (global.get $xml))
    (block $all_done
      (loop $tags
        (br_if $all_done (i32.ge_u (local.get $p) (local.get $end)))
        (if (i32.ne (i32.load8_u (local.get $p)) (i32.const 60)) ;; not '<'
          (then
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $tags)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $c (i32.load8_u (local.get $p)))
        ;; closing tags, comments and processing instructions: skip
        (br_if $tags (i32.or (i32.or (i32.eq (local.get $c) (i32.const 47)) (i32.eq (local.get $c) (i32.const 33)))
                             (i32.eq (local.get $c) (i32.const 63))))
        (local.set $ns (local.get $p))
        (block $name_done
          (loop $name
            (br_if $name_done (i32.ge_u (local.get $p) (local.get $end)))
            (br_if $name_done (i32.eqz (call $is_name (i32.load8_u (local.get $p)))))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $name)))
        (local.set $student
          (i32.and (i32.eq (i32.sub (local.get $p) (local.get $ns)) (i32.const 7))
                   (call $memeq (local.get $ns) (i32.const 1100) (i32.const 7))))
        ;; attributes up to '>'
        (block $attrs_done
          (loop $attrs
            (br_if $attrs_done (i32.ge_u (local.get $p) (local.get $end)))
            (br_if $attrs_done (i32.eq (i32.load8_u (local.get $p)) (i32.const 62))) ;; '>'
            ;; skip spaces and '/'
            (block $skip_done
              (loop $skip
                (br_if $skip_done (i32.ge_u (local.get $p) (local.get $end)))
                (local.set $c (i32.load8_u (local.get $p)))
                (br_if $skip_done (i32.eqz (i32.or (call $is_space (local.get $c)) (i32.eq (local.get $c) (i32.const 47)))))
                (local.set $p (i32.add (local.get $p) (i32.const 1)))
                (br $skip)))
            (br_if $attrs_done (i32.ge_u (local.get $p) (local.get $end)))
            (br_if $attrs_done (i32.eq (i32.load8_u (local.get $p)) (i32.const 62)))
            (local.set $an (local.get $p))
            (block $an_done
              (loop $an_loop
                (br_if $an_done (i32.ge_u (local.get $p) (local.get $end)))
                (local.set $c (i32.load8_u (local.get $p)))
                (br_if $an_done (i32.or (i32.or (i32.eq (local.get $c) (i32.const 61)) (call $is_space (local.get $c)))
                                        (i32.eq (local.get $c) (i32.const 62))))
                (local.set $p (i32.add (local.get $p) (i32.const 1)))
                (br $an_loop)))
            (local.set $alen (i32.sub (local.get $p) (local.get $an)))
            (block $sp_done
              (loop $sp
                (br_if $sp_done (i32.ge_u (local.get $p) (local.get $end)))
                (br_if $sp_done (i32.eqz (call $is_space (i32.load8_u (local.get $p)))))
                (local.set $p (i32.add (local.get $p) (i32.const 1)))
                (br $sp)))
            (br_if $attrs (i32.ne (i32.load8_u (local.get $p)) (i32.const 61))) ;; no '=': next attribute
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (block $sp2_done
              (loop $sp2
                (br_if $sp2_done (i32.ge_u (local.get $p) (local.get $end)))
                (br_if $sp2_done (i32.eqz (call $is_space (i32.load8_u (local.get $p)))))
                (local.set $p (i32.add (local.get $p) (i32.const 1)))
                (br $sp2)))
            (local.set $q (i32.load8_u (local.get $p)))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (local.set $vs (local.get $p))
            (block $v_done
              (loop $v
                (br_if $v_done (i32.ge_u (local.get $p) (local.get $end)))
                (br_if $v_done (i32.eq (i32.load8_u (local.get $p)) (local.get $q)))
                (local.set $p (i32.add (local.get $p) (i32.const 1)))
                (br $v)))
            (if (i32.and (local.get $student)
                         (i32.and (i32.eq (local.get $alen) (i32.const 4))
                                  (call $memeq (local.get $an) (i32.const 1120) (i32.const 4))))
              (then (call $emit (local.get $vs) (local.get $p))))
            (if (i32.lt_u (local.get $p) (local.get $end))
              (then (local.set $p (i32.add (local.get $p) (i32.const 1)))))
            (br $attrs)))
        (br $tags))))

  (func $main (export "_start")
    ;; the XML text ends where its data segment ends: 2048 + length
    (call $print_names (i32.add (global.get $xml) (i32.const 407)))
    (call $flush))
)
