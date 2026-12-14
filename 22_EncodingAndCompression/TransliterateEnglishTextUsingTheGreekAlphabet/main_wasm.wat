;; Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Hand-written WAT for WASI preview 1.
;; The table at offset 0 has 66 entries of 4 bytes: key byte 1, key byte 2 (0 for a one-letter key), then the
;; two UTF-8 bytes of the Greek letter. Two-letter keys come first so "ch" is found before "c" (as in main_py.py).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)

  (data (i32.const 0) "\63\68\cf\87\74\68\ce\b8\70\73\cf\88\70\68\cf\86\43\68\ce\a7\54\68\ce\98\50\73\ce\a8\50\68\ce\a6\65\65\ce\b7\63\6b\ce\ba\72\68\cf\81\6b\68\cf\87\4b\68\ce\a7\6f\6f\cf\89\61\00\ce\b1\62\00\ce\b2\63\00\ce\ba\64\00\ce\b4\65\00\ce\b5\66\00\cf\86\67\00\ce\b3\68\00\ce\b7\69\00\ce\b9\6a\00\ce\b9\6b\00\ce\ba\6c\00\ce\bb\6d\00\ce\bc\6e\00\ce\bd\6f\00\ce\bf\70\00\cf\80\71\00\ce\ba\72\00\cf\81\73\00\cf\83\74\00\cf\84\75\00\cf\85\76\00\ce\b2\77\00\cf\89\78\00\ce\be\79\00\cf\85\7a\00\ce\b6\44\00\ce\94\46\00\ce\a6\47\00\ce\93\4a\00\ce\99\4c\00\ce\9b\50\00\ce\a0\51\00\ce\9a\52\00\ce\a1\53\00\ce\a3\59\00\ce\a5\57\00\ce\a9\58\00\ce\9e\41\00\ce\91\42\00\ce\92\43\00\ce\9a\45\00\ce\95\48\00\ce\97\49\00\ce\99\4b\00\ce\9a\4d\00\ce\9c\4e\00\ce\9d\4f\00\ce\9f\54\00\ce\a4\55\00\ce\a5\56\00\ce\92\5a\00\ce\96")
  (data (i32.const 512) "I was looking at some rhododendrons in my back garden,\0adressed in my khaki shorts, when the telephone rang.\0aAs I answered it, I cheerfully glimpsed that the July sun\0acaused a fragment of black pine wax to ooze on the velvet quilt\0alaying in my patio.\00")

  (global $out_len (mut i32) (i32.const 0))

  ;; append one byte to the output buffer at offset 2048
  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 2048) (global.get $out_len)) (local.get $c))
    (global.set $out_len (i32.add (global.get $out_len) (i32.const 1))))

  (func $is_letter (param $c i32) (result i32)
    (i32.or
      (i32.lt_u (i32.sub (local.get $c) (i32.const 97)) (i32.const 26))
      (i32.lt_u (i32.sub (local.get $c) (i32.const 65)) (i32.const 26))))

  (func $main (export "_start")
    (local $pos i32) (local $ch i32) (local $next i32) (local $i i32) (local $ent i32)
    (local $k0 i32) (local $k1 i32) (local $hit i32)
    (local.set $pos (i32.const 512))
    (block $done
      (loop $scan
        (local.set $ch (i32.load8_u (local.get $pos)))
        (br_if $done (i32.eqz (local.get $ch)))
        (local.set $next (i32.load8_u (i32.add (local.get $pos) (i32.const 1))))
        (local.set $hit (i32.const 0))
        (local.set $i (i32.const 0))
        (block $found
          (loop $try
            (br_if $found (i32.ge_u (local.get $i) (i32.const 66)))
            (local.set $ent (i32.shl (local.get $i) (i32.const 2)))
            (local.set $k0 (i32.load8_u (local.get $ent)))
            (local.set $k1 (i32.load8_u (i32.add (local.get $ent) (i32.const 1))))
            (if (i32.and
                  (i32.eq (local.get $k0) (local.get $ch))
                  (i32.or (i32.eqz (local.get $k1)) (i32.eq (local.get $k1) (local.get $next))))
              (then
                ;; a final s (not followed by a letter) becomes the final sigma
                (if (i32.and
                      (i32.and (i32.eq (local.get $k0) (i32.const 115)) (i32.eqz (local.get $k1)))
                      (i32.eqz (call $is_letter (local.get $next))))
                  (then
                    (call $putc (i32.const 0xcf))
                    (call $putc (i32.const 0x82)))
                  (else
                    (call $putc (i32.load8_u (i32.add (local.get $ent) (i32.const 2))))
                    (call $putc (i32.load8_u (i32.add (local.get $ent) (i32.const 3))))))
                (local.set $pos (i32.add (local.get $pos)
                  (select (i32.const 1) (i32.const 2) (i32.eqz (local.get $k1)))))
                (local.set $hit (i32.const 1))
                (br $found)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $try)))
        (if (i32.eqz (local.get $hit))
          (then
            (call $putc (local.get $ch))
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))))
        (br $scan)))
    (call $putc (i32.const 10))
    ;; one iovec at offset 1024: buffer pointer and length
    (i32.store (i32.const 1024) (i32.const 2048))
    (i32.store (i32.const 1028) (global.get $out_len))
    (drop (call $fd_write (i32.const 1) (i32.const 1024) (i32.const 1) (i32.const 1032))))
)
