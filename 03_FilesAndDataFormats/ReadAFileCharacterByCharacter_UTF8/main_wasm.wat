;; Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI. The file is read with path_open/fd_read; each UTF-8 character is found from its
;; lead byte (it says how many bytes the character has) and written with a newline.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 6)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write/fd_read   8..11  result       12..15 opened fd
  ;;   2048.. string constants
  ;;   65536..  file contents (up to 64 KB)
  ;;   262144.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 262144))
  (data (i32.const 2048) "\72\73\63\2f\69\6e\70\75\74\2e\74\78\74") ;; "rsc/input.txt"
  (data (i32.const 2080) "\41\6e\20\65\72\72\6f\72\20\6f\63\63\75\72\72\65\64\3a\20\63\61\6e\20\6e\6f\74\20\72\65\61\64\20\72\73\63\2f\69\6e\70\75\74\2e\74\78\74\0a") ;; "An error occurred: can not read rsc/input.txt\n"

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 262144))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 262144)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 262144)))

  ;; read the whole file into memory at 65536; returns the byte count or -1 on error
  (func $read_file (result i32) (local $fd i32) (local $total i32) (local $n i32)
    (if (i32.ne (call $path_open (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 13)
                  (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 12))
                (i32.const 0))
      (then (return (i32.const -1))))
    (local.set $fd (i32.load (i32.const 12)))
    (loop $more
      (i32.store (i32.const 0) (i32.add (i32.const 65536) (local.get $total)))
      (i32.store (i32.const 4) (i32.const 65536))
      (if (i32.ne (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)) (i32.const 0))
        (then (return (i32.const -1))))
      (local.set $n (i32.load (i32.const 8)))
      (local.set $total (i32.add (local.get $total) (local.get $n)))
      (br_if $more (i32.gt_u (local.get $n) (i32.const 0))))
    (local.get $total))

  ;; number of bytes of the UTF-8 character that starts with this lead byte
  (func $char_len (param $lead i32) (result i32)
    (if (i32.ge_u (local.get $lead) (i32.const 0xF0)) (then (return (i32.const 4))))
    (if (i32.ge_u (local.get $lead) (i32.const 0xE0)) (then (return (i32.const 3))))
    (if (i32.ge_u (local.get $lead) (i32.const 0xC0)) (then (return (i32.const 2))))
    (i32.const 1))

  (func (export "_start")
    (local $end i32) (local $pos i32) (local $n i32) (local $i i32)
    (local.set $end (call $read_file))
    (if (i32.lt_s (local.get $end) (i32.const 0))
      (then
        (i32.store (i32.const 0) (i32.const 2080))
        (i32.store (i32.const 4) (i32.const 46))
        (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
        (return)))
    (local.set $end (i32.add (local.get $end) (i32.const 65536)))
    (local.set $pos (i32.const 65536))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $pos) (local.get $end)))
        (local.set $n (call $char_len (i32.load8_u (local.get $pos))))
        (if (i32.gt_u (i32.add (local.get $pos) (local.get $n)) (local.get $end))
          (then (local.set $n (i32.sub (local.get $end) (local.get $pos)))))
        (local.set $i (i32.const 0))
        (loop $copy
          (call $putc (i32.load8_u (i32.add (local.get $pos) (local.get $i))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $copy (i32.lt_u (local.get $i) (local.get $n))))
        (call $putc (i32.const 10))
        (local.set $pos (i32.add (local.get $pos) (local.get $n)))
        (br $next)))
    (call $flush))
)
