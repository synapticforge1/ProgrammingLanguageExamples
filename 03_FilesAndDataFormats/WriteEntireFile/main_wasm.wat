;; Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Changed (D82): works in a fresh work_wasm/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
;; WebAssembly text format using WASI preview 1. Files live in the preopened directory ".":
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_create_directory"
    (func $path_create_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_remove_directory"
    (func $path_remove_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_unlink_file"
    (func $path_unlink_file (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "poll_oneoff"
    (func $poll_oneoff (param i32 i32 i32 i32) (result i32)))

  ;; Memory layout: 0..7 iovec, 8..11 count result, 12..15 opened fd, 16..47 digits scratch, 128 poll subscription, 192 poll event, 224 event count,
  ;; 256 "work_wasm" (9), 288 "work_wasm/filename.txt" (22), 336 old text (38), 384 new text (12),
  ;; 512 "wrote filename.txt (" (20), 544 "overwrote filename.txt (" (24), 576 " bytes)\n" (8),
  ;; 592 "read back: " (11), 608 "\n" (1), 4096.. text read back (1 page holds 65536)
  (memory (export "memory") 1)
  (data (i32.const 256) "work_wasm")
  (data (i32.const 288) "work_wasm/filename.txt")
  (data (i32.const 336) "Old content, longer than the new text.")
  (data (i32.const 384) "Sample text.")
  (data (i32.const 512) "wrote filename.txt (")
  (data (i32.const 544) "overwrote filename.txt (")
  (data (i32.const 576) " bytes)\0a")
  (data (i32.const 592) "read back: ")
  (data (i32.const 608) "\0a")

  ;; print len bytes at ptr on stdout
  (func $puts (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; print a non-negative integer
  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 48))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (call $puts (local.get $p) (i32.sub (i32.const 48) (local.get $p))))

  ;; Sleep 20 ms with a monotonic-clock subscription of poll_oneoff.
  (func $sleep20
    (i64.store (i32.const 128) (i64.const 0))          ;; userdata
    (i32.store8 (i32.const 136) (i32.const 0))         ;; tag: clock
    (i32.store (i32.const 144) (i32.const 1))          ;; clock id: monotonic
    (i64.store (i32.const 152) (i64.const 20000000))   ;; timeout in ns
    (i64.store (i32.const 160) (i64.const 0))          ;; precision
    (i32.store16 (i32.const 168) (i32.const 0))        ;; flags: relative
    (drop (call $poll_oneoff (i32.const 128) (i32.const 192) (i32.const 1) (i32.const 224))))

  ;; Remove work_wasm/filename.txt and work_wasm, retrying up to 50 times with a 20 ms sleep until the folder is gone
  ;; (errno 0 = removed, 44 = not there); Windows can briefly hold a deleted file.
  (func $cleanup (local $i i32) (local $rc i32)
    (loop $again
      (drop (call $path_unlink_file (i32.const 3) (i32.const 288) (i32.const 22)))
      (local.set $rc (call $path_remove_directory (i32.const 3) (i32.const 256) (i32.const 9)))
      (if (i32.and (i32.ne (local.get $rc) (i32.const 0)) (i32.ne (local.get $rc) (i32.const 44)))
        (then
          (call $sleep20)
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $again (i32.lt_u (local.get $i) (i32.const 50)))))))

  ;; (over)write work_wasm/filename.txt with len bytes at ptr; returns len, or -1 on error
  (func $write_entire_file (param $ptr i32) (param $len i32) (result i32)
    (local $fd i32)
    ;; oflags 9 = create + truncate; rights: everything
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 288) (i32.const 22) (i32.const 9)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const -1))))
    (local.set $fd (i32.load (i32.const 12)))
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (local.get $fd)))
    (local.get $len))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $len i32)
    (call $cleanup)
    (drop (call $path_create_directory (i32.const 3) (i32.const 256) (i32.const 9)))

    (call $puts (i32.const 512) (i32.const 20))
    (call $put_int (call $write_entire_file (i32.const 336) (i32.const 38)))
    (call $puts (i32.const 576) (i32.const 8))

    (call $puts (i32.const 544) (i32.const 24))
    (call $put_int (call $write_entire_file (i32.const 384) (i32.const 12)))
    (call $puts (i32.const 576) (i32.const 8))

    ;; read the file back
    (if (i32.eqz
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 288) (i32.const 22) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12)))
      (then
        (local.set $fd (i32.load (i32.const 12)))
        (block $eof
          (loop $read
            (i32.store (i32.const 0) (i32.add (i32.const 4096) (local.get $len)))
            (i32.store (i32.const 4) (i32.sub (i32.const 60000) (local.get $len)))
            (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
            (local.set $n (i32.load (i32.const 8)))
            (br_if $eof (i32.eqz (local.get $n)))
            (local.set $len (i32.add (local.get $len) (local.get $n)))
            (br $read)))
        (drop (call $fd_close (local.get $fd)))))
    (call $puts (i32.const 592) (i32.const 11))
    (call $puts (i32.const 4096) (local.get $len))
    (call $puts (i32.const 608) (i32.const 1))

    (call $cleanup))
)
