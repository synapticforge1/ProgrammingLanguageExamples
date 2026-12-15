;; Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
;; Transliterated from main_go.go (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Words are split on single spaces (an empty word is a double space).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes written, 1024.. the text (323 bytes), 4096.. output buffer
  (global $out (mut i32) (i32.const 4096))
  (global $text i32 (i32.const 1024))
  (global $len i32 (i32.const 323))

  (data (i32.const 1024) "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour.")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; copy text[s..e) to the output
  (func $put_range (param $s i32) (param $e i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $s) (local.get $e)))
        (call $putc (i32.load8_u (i32.add (global.get $text) (local.get $s))))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $next))))

  ;; greedy wrap of the whole text at line_width, then a newline
  (func $wrap (param $line_width i32)
    (local $s i32) (local $e i32) (local $wl i32) (local $space_left i32) (local $first i32)
    (local.set $first (i32.const 1))
    (block $done
      (loop $words
        ;; find the end of the word that starts at s
        (local.set $e (local.get $s))
        (block $found
          (loop $scan
            (br_if $found (i32.ge_u (local.get $e) (global.get $len)))
            (br_if $found (i32.eq (i32.load8_u (i32.add (global.get $text) (local.get $e))) (i32.const 32)))
            (local.set $e (i32.add (local.get $e) (i32.const 1)))
            (br $scan)))
        (local.set $wl (i32.sub (local.get $e) (local.get $s)))
        (if (local.get $first)
          (then
            (local.set $first (i32.const 0))
            (local.set $space_left (i32.sub (local.get $line_width) (local.get $wl))))
          (else
            (if (i32.gt_s (i32.add (local.get $wl) (i32.const 1)) (local.get $space_left))
              (then
                (call $putc (i32.const 10))
                (local.set $space_left (i32.sub (local.get $line_width) (local.get $wl))))
              (else
                (call $putc (i32.const 32))
                (local.set $space_left
                  (i32.sub (local.get $space_left) (i32.add (i32.const 1) (local.get $wl))))))))
        (call $put_range (local.get $s) (local.get $e))
        (br_if $done (i32.ge_u (local.get $e) (global.get $len)))
        (local.set $s (i32.add (local.get $e) (i32.const 1)))
        (br $words)))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $wrap (i32.const 75))
    (call $putc (i32.const 10))
    (call $wrap (i32.const 45))
    (call $putc (i32.const 10))
    (call $wrap (i32.const 85))
    (call $flush)))
