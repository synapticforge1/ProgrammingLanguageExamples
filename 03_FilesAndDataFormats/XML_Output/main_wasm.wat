;; Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1 for output. WASM has no XML library, so a small hand-written writer
;; emits the task's fixed elements with entity substitution (& < >, and " inside attribute values).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024+64*i   name i (NUL-terminated)   1280+128*i  remark i (NUL-terminated)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "April\00")
  (data (i32.const 1088) "Tam O'Shanter\00")
  (data (i32.const 1152) "Emily\00")
  (data (i32.const 1280) "Bubbly: I'm > Tam and <= Emily\00")
  (data (i32.const 1408) "Burns: \22When chapman billies leave the street ...\22\00")
  (data (i32.const 1536) "Short & shrift\00")

  (data (i32.const 2048) "<CharacterRemarks>\0a\00")
  (data (i32.const 2112) "    <Character name=\22\00")
  (data (i32.const 2176) "\22>\00")
  (data (i32.const 2240) "</Character>\0a\00")
  (data (i32.const 2304) "</CharacterRemarks>\0a\00")
  (data (i32.const 2368) "&amp;\00")
  (data (i32.const 2400) "&lt;\00")
  (data (i32.const 2432) "&gt;\00")
  (data (i32.const 2464) "&quot;\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; copy a NUL-terminated string unchanged
  (func $put_str (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  ;; copy a NUL-terminated string with the XML entities substituted; $attr = 1 also escapes "
  (func $put_escaped (param $p i32) (param $attr i32) (local $c i32)
    (block $done
      (loop $next
        (local.set $c (i32.load8_u (local.get $p)))
        (br_if $done (i32.eqz (local.get $c)))
        (if (i32.eq (local.get $c) (i32.const 38))        ;; &
          (then (call $put_str (i32.const 2368)))
          (else (if (i32.eq (local.get $c) (i32.const 60)) ;; <
            (then (call $put_str (i32.const 2400)))
            (else (if (i32.eq (local.get $c) (i32.const 62)) ;; >
              (then (call $put_str (i32.const 2432)))
              (else (if (i32.and (i32.eq (local.get $c) (i32.const 34)) (local.get $attr)) ;; "
                (then (call $put_str (i32.const 2464)))
                (else (call $putc (local.get $c))))))))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $main (export "_start") (local $i i32)
    (call $put_str (i32.const 2048))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 3)))
        (call $put_str (i32.const 2112))
        (call $put_escaped (i32.add (i32.const 1024) (i32.mul (local.get $i) (i32.const 64))) (i32.const 1))
        (call $put_str (i32.const 2176))
        (call $put_escaped (i32.add (i32.const 1280) (i32.mul (local.get $i) (i32.const 128))) (i32.const 0))
        (call $put_str (i32.const 2240))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $put_str (i32.const 2304))
    (call $flush)))
