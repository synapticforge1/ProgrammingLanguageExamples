;; Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   2048..   NUL-terminated output fragments    8192..  the CSV text (NUL-terminated)
  ;;   16384..  output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 16384))

  (data (i32.const 2048)
    "<TABLE border=\22" "1\22 summary=\22csv2html extra program output\22>\0a  <THEAD bgcolor=\22yellow\22>\0a\00")
  (data (i32.const 2304) "  </THEAD>\0a  <TBODY bgcolor=\22orange\22>\0a\00")
  (data (i32.const 2432) "  </TBODY>\0a</TABLE>\0a\00")
  (data (i32.const 2500) "    <TR>\0a\00")
  (data (i32.const 2520) "    </TR>\0a\00")
  (data (i32.const 2540) "      <\00")

  ;; the shared CSV text
  (data (i32.const 8192)
    "Character,Speech\0a"
    "The multitude,The messiah! Show us the messiah!\0a"
    "Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>\0a"
    "The multitude,Who are you?\0a"
    "Brians mother,I'm his mother; that's who!\0a"
    "The multitude,Behold his mother! Behold his mother!\00")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; write a NUL-terminated string
  (func $put_z (param $p i32)
    (loop $next
      (if (i32.load8_u (local.get $p))
        (then
          (call $putc (i32.load8_u (local.get $p)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $next)))))

  ;; write a cell character, escaping <, > and &
  (func $esc (param $c i32)
    (if (i32.eq (local.get $c) (i32.const 60))
      (then (call $putc (i32.const 38)) (call $putc (i32.const 108)) (call $putc (i32.const 116)) (call $putc (i32.const 59)) (return)))
    (if (i32.eq (local.get $c) (i32.const 62))
      (then (call $putc (i32.const 38)) (call $putc (i32.const 103)) (call $putc (i32.const 116)) (call $putc (i32.const 59)) (return)))
    (if (i32.eq (local.get $c) (i32.const 38))
      (then
        (call $putc (i32.const 38)) (call $putc (i32.const 97)) (call $putc (i32.const 109))
        (call $putc (i32.const 112)) (call $putc (i32.const 59)) (return)))
    (call $putc (local.get $c)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 16384))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 16384)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 16384)))

  ;; write <tag> where tag is "T" + $second ('H' or 'D'); $close adds the slash
  (func $put_tag (param $second i32) (param $close i32)
    (call $putc (i32.const 60))
    (if (local.get $close) (then (call $putc (i32.const 47))))
    (call $putc (i32.const 84))
    (call $putc (local.get $second))
    (call $putc (i32.const 62)))

  (func $main (export "_start")
    (local $p i32) (local $c i32) (local $row i32) (local $second i32)
    (local.set $p (i32.const 8192))
    (call $put_z (i32.const 2048))
    (block $done
      (loop $line
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (local.set $second (select (i32.const 72) (i32.const 68) (i32.eqz (local.get $row)))) ;; H for row 0, else D
        (if (i32.eq (local.get $row) (i32.const 1)) (then (call $put_z (i32.const 2304))))
        (call $put_z (i32.const 2500))
        (block $eol
          (loop $cell
            (call $put_z (i32.const 2540))
            (call $putc (i32.const 84))
            (call $putc (local.get $second))
            (call $putc (i32.const 62))
            (loop $chars
              (local.set $c (i32.load8_u (local.get $p)))
              (if (i32.and
                    (i32.and (i32.ne (local.get $c) (i32.const 44)) (i32.ne (local.get $c) (i32.const 10)))
                    (i32.ne (local.get $c) (i32.const 0)))
                (then
                  (call $esc (local.get $c))
                  (local.set $p (i32.add (local.get $p) (i32.const 1)))
                  (br $chars))))
            (call $put_tag (local.get $second) (i32.const 1))
            (call $putc (i32.const 10))
            (if (i32.eq (local.get $c) (i32.const 44))
              (then (local.set $p (i32.add (local.get $p) (i32.const 1))) (br $cell)))))
        (call $put_z (i32.const 2520))
        (if (i32.eq (local.get $c) (i32.const 10)) (then (local.set $p (i32.add (local.get $p) (i32.const 1)))))
        (local.set $row (i32.add (local.get $row) (i32.const 1)))
        (br $line)))
    (call $put_z (i32.const 2432))
    (call $flush))
)
