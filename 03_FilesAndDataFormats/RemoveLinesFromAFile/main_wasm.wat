;; Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Works in a fresh work_wasm/ folder (D82): copies rsc/input_original.txt there, removes 3 lines from line 2, prints before and after, cleans up. Retries removal (Windows can briefly hold a deleted file; poll_oneoff sleeps 20 ms).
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
  (import "wasi_snapshot_preview1" "path_filestat_get"
    (func $path_filestat_get (param i32 i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "poll_oneoff"
    (func $poll_oneoff (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_unlink_file"
    (func $path_unlink_file (param i32 i32 i32) (result i32)))

  ;; Memory layout: 0..7 iovec, 8..11 count result, 12..15 opened fd,
  ;; 256 "work_wasm" (9), 288 "work_wasm/input.txt" (19), 336 "rsc/input_original.txt" (22),
  ;; 384 "input.txt does not exist\n" (25), 432 "The starting line is beyond the length of the file\n" (51),
  ;; 512 "Attempting to remove some lines which are beyond the end of the file\n" (69),
  ;; 608 "\nContents of input.txt " (23), 640 "before removal" (14),
  ;; 672 "after removal of 3 lines starting from the second" (49), 736 ":\n" (2), 752 "\n" (1),
  ;; 8192.. the file text (buffer 1, up to 8000 bytes), 24576.. the kept text (buffer 2)
  (memory (export "memory") 1)
  (data (i32.const 256) "work_wasm")
  (data (i32.const 288) "work_wasm/input.txt")
  (data (i32.const 336) "rsc/input_original.txt")
  (data (i32.const 384) "input.txt does not exist\0a")
  (data (i32.const 432) "The starting line is beyond the length of the file\0a")
  (data (i32.const 512) "Attempting to remove some lines which are beyond the end of the file\0a")
  (data (i32.const 608) "\0aContents of input.txt ")
  (data (i32.const 640) "before removal")
  (data (i32.const 672) "after removal of 3 lines starting from the second")
  (data (i32.const 736) ":\0a")
  (data (i32.const 752) "\0a")

  ;; print len bytes at ptr on stdout
  (func $puts (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; Sleep 20 ms with a monotonic-clock subscription of poll_oneoff (scratch at 128..240).
  (func $sleep20
    (i64.store (i32.const 128) (i64.const 0))          ;; userdata
    (i32.store8 (i32.const 136) (i32.const 0))         ;; tag: clock
    (i32.store (i32.const 144) (i32.const 1))          ;; clock id: monotonic
    (i64.store (i32.const 152) (i64.const 20000000))   ;; timeout in ns
    (i64.store (i32.const 160) (i64.const 0))          ;; precision
    (i32.store16 (i32.const 168) (i32.const 0))        ;; flags: relative
    (drop (call $poll_oneoff (i32.const 128) (i32.const 192) (i32.const 1) (i32.const 224))))

  ;; remove work_wasm/input.txt and work_wasm; Windows can briefly hold a deleted file,
  ;; so retry up to 50 times, 20 ms apart, while work_wasm still exists
  (func $cleanup (local $i i32)
    (loop $retry
      (drop (call $path_unlink_file (i32.const 3) (i32.const 288) (i32.const 19)))
      (drop (call $path_remove_directory (i32.const 3) (i32.const 256) (i32.const 9)))
      ;; path_filestat_get returns 0 while the folder exists (stat result at 64..128)
      (if (i32.eqz (call $path_filestat_get (i32.const 3) (i32.const 1) (i32.const 256) (i32.const 9) (i32.const 64)))
        (then
          (call $sleep20)
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $retry (i32.lt_u (local.get $i) (i32.const 50)))))))

  ;; read the file at path into dst; returns its length, or -1 when it cannot be opened
  (func $read_file (param $path i32) (param $plen i32) (param $dst i32) (result i32)
    (local $fd i32) (local $n i32) (local $len i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (local.get $path) (local.get $plen) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const -1))))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (local.get $dst) (local.get $len)))
        (i32.store (i32.const 4) (i32.sub (i32.const 8000) (local.get $len)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (local.set $len (i32.add (local.get $len) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))
    (local.get $len))

  ;; (over)write the file at path with len bytes at src
  (func $write_file (param $path i32) (param $plen i32) (param $src i32) (param $len i32)
    (local $fd i32)
    ;; oflags 9 = create + truncate
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (local.get $path) (local.get $plen) (i32.const 9)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return)))
    (local.set $fd (i32.load (i32.const 12)))
    (i32.store (i32.const 0) (local.get $src))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (local.get $fd))))

  ;; space, tab or carriage return
  (func $is_space (param $c i32) (result i32)
    (i32.or (i32.eq (local.get $c) (i32.const 32))
      (i32.or (i32.eq (local.get $c) (i32.const 9)) (i32.eq (local.get $c) (i32.const 13)))))

  ;; print the bytes s..e without leading and trailing space, then a newline
  (func $put_trimmed (param $s i32) (param $e i32)
    (block $ld
      (loop $lt
        (br_if $ld (i32.ge_u (local.get $s) (local.get $e)))
        (br_if $ld (i32.eqz (call $is_space (i32.load8_u (local.get $s)))))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $lt)))
    (block $td
      (loop $tt
        (br_if $td (i32.ge_u (local.get $s) (local.get $e)))
        (br_if $td (i32.eqz (call $is_space (i32.load8_u (i32.sub (local.get $e) (i32.const 1))))))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (br $tt)))
    (call $puts (local.get $s) (i32.sub (local.get $e) (local.get $s)))
    (call $puts (i32.const 752) (i32.const 1)))

  ;; print_file("input.txt", message): a blank line, the header, then every line trimmed
  (func $print_file (param $msg i32) (param $mlen i32)
    (local $len i32) (local $p i32) (local $end i32) (local $ls i32)
    (local.set $len (call $read_file (i32.const 288) (i32.const 19) (i32.const 8192)))
    (if (i32.lt_s (local.get $len) (i32.const 0))
      (then (call $puts (i32.const 384) (i32.const 25)) (return)))
    (call $puts (i32.const 608) (i32.const 23))
    (call $puts (local.get $msg) (local.get $mlen))
    (call $puts (i32.const 736) (i32.const 2))
    (local.set $p (i32.const 8192))
    (local.set $end (i32.add (i32.const 8192) (local.get $len)))
    (block $done
      (loop $line
        (br_if $done (i32.ge_u (local.get $p) (local.get $end)))
        (local.set $ls (local.get $p))
        (block $eol
          (loop $find
            (br_if $eol (i32.ge_u (local.get $p) (local.get $end)))
            (br_if $eol (i32.eq (i32.load8_u (local.get $p)) (i32.const 10)))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $find)))
        (call $put_trimmed (local.get $ls) (local.get $p))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $line))))

  ;; remove num lines starting at line start (1-based) from work_wasm/input.txt
  (func $remove_lines (param $start i32) (param $num i32)
    (local $len i32) (local $size i32) (local $n i32) (local $i i32) (local $line i32)
    (local $a i32) (local $b i32) (local $out i32)
    (local.set $len (call $read_file (i32.const 288) (i32.const 19) (i32.const 8192)))
    (if (i32.lt_s (local.get $len) (i32.const 0))
      (then (call $puts (i32.const 384) (i32.const 25)) (return)))
    ;; number of lines: every newline ends one, and a last line may have none
    (loop $count
      (if (i32.lt_u (local.get $i) (local.get $len))
        (then
          (if (i32.eq (i32.load8_u (i32.add (i32.const 8192) (local.get $i))) (i32.const 10))
            (then (local.set $size (i32.add (local.get $size) (i32.const 1)))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $count))))
    (if (i32.and (i32.gt_u (local.get $len) (i32.const 0))
          (i32.ne (i32.load8_u (i32.add (i32.const 8191) (local.get $len))) (i32.const 10)))
      (then (local.set $size (i32.add (local.get $size) (i32.const 1)))))
    (if (i32.gt_u (local.get $start) (local.get $size))
      (then (call $puts (i32.const 432) (i32.const 51)) (return)))
    (local.set $n (local.get $num))
    (if (i32.gt_u (i32.sub (i32.add (local.get $start) (local.get $num)) (i32.const 1)) (local.get $size))
      (then
        (call $puts (i32.const 512) (i32.const 69))
        (local.set $n (i32.add (i32.sub (local.get $size) (local.get $start)) (i32.const 1)))))
    ;; byte offsets where the removed range begins (a) and ends (b)
    (local.set $a (local.get $len))
    (local.set $b (local.get $len))
    (local.set $line (i32.const 1))
    (if (i32.eq (local.get $start) (i32.const 1)) (then (local.set $a (i32.const 0))))
    (local.set $i (i32.const 0))
    (loop $scan
      (if (i32.lt_u (local.get $i) (local.get $len))
        (then
          (if (i32.eq (i32.load8_u (i32.add (i32.const 8192) (local.get $i))) (i32.const 10))
            (then
              (local.set $line (i32.add (local.get $line) (i32.const 1)))
              (if (i32.eq (local.get $line) (local.get $start))
                (then (local.set $a (i32.add (local.get $i) (i32.const 1)))))
              (if (i32.eq (local.get $line) (i32.add (local.get $start) (local.get $n)))
                (then (local.set $b (i32.add (local.get $i) (i32.const 1)))))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $scan))))
    ;; kept text = bytes 0..a followed by bytes b..len
    (memory.copy (i32.const 24576) (i32.const 8192) (local.get $a))
    (memory.copy (i32.add (i32.const 24576) (local.get $a))
                 (i32.add (i32.const 8192) (local.get $b))
                 (i32.sub (local.get $len) (local.get $b)))
    (local.set $out (i32.add (local.get $a) (i32.sub (local.get $len) (local.get $b))))
    (call $write_file (i32.const 288) (i32.const 19) (i32.const 24576) (local.get $out)))

  (func $main (export "_start")
    (local $len i32)
    (call $cleanup)
    (drop (call $path_create_directory (i32.const 3) (i32.const 256) (i32.const 9)))
    (local.set $len (call $read_file (i32.const 336) (i32.const 22) (i32.const 8192)))
    (call $write_file (i32.const 288) (i32.const 19) (i32.const 8192) (local.get $len))

    (call $print_file (i32.const 640) (i32.const 14))
    (call $remove_lines (i32.const 2) (i32.const 3))
    (call $print_file (i32.const 672) (i32.const 49))
    (call $cleanup))
)
