;; Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1: works in work_wasm/ on a copy of rsc/data.csv (fd 3, --dir .) and has no CSV library, so it cuts the fields itself (D82); removal retries (Windows can briefly hold a deleted file).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_create_directory"
    (func $path_create_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_remove_directory"
    (func $path_remove_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_unlink_file"
    (func $path_unlink_file (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_filestat_get"
    (func $path_filestat_get (param i32 i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "poll_oneoff"
    (func $poll_oneoff (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))

  (memory (export "memory") 2)
  ;; Memory layout: 0..7 iovec, 8..11 byte count, 16..19 opened fd, 2048.. strings,
  ;; 8192 sample, 16384 copy read back, 24576 revised text, 32768 revised read back
  (data (i32.const 2048) "work_wasm")                  ;; 9 bytes
  (data (i32.const 2064) "work_wasm/data.csv")          ;; 18 bytes
  (data (i32.const 2096) "work_wasm/data_revised.csv")  ;; 26 bytes
  (data (i32.const 2144) "rsc/data.csv")                ;; 12 bytes
  (data (i32.const 2160) "SUM")                         ;; 3 bytes
  (data (i32.const 2176) "NA")                          ;; 2 bytes

  (func $print (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; sleep 20 ms with one relative clock subscription (poll_oneoff); subscription at 3000, events at 3100
  (func $sleep20ms
    (i64.store (i32.const 3000) (i64.const 0))          ;; userdata
    (i32.store8 (i32.const 3008) (i32.const 0))         ;; tag: clock
    (i32.store (i32.const 3016) (i32.const 1))          ;; clock id: monotonic
    (i64.store (i32.const 3024) (i64.const 20000000))   ;; timeout in ns
    (i64.store (i32.const 3032) (i64.const 0))          ;; precision
    (i32.store16 (i32.const 3040) (i32.const 0))        ;; relative
    (drop (call $poll_oneoff (i32.const 3000) (i32.const 3100) (i32.const 1) (i32.const 3200))))

  ;; Windows can briefly hold a deleted file, so removal retries (up to 50 times, 20 ms apart)
  (func $remove_work (local $i i32)
    (block $done
      (loop $again
        (drop (call $path_unlink_file (i32.const 3) (i32.const 2064) (i32.const 18)))
        (drop (call $path_unlink_file (i32.const 3) (i32.const 2096) (i32.const 26)))
        (drop (call $path_remove_directory (i32.const 3) (i32.const 2048) (i32.const 9)))
        ;; the folder is gone when path_filestat_get fails
        (br_if $done (i32.ne (call $path_filestat_get (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 9) (i32.const 3300)) (i32.const 0)))
        (call $sleep20ms)
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $again (i32.lt_u (local.get $i) (i32.const 50)))))
    ;; after the 50 tries: one last plain removal, then stop if the folder is still there
    (drop (call $path_remove_directory (i32.const 3) (i32.const 2048) (i32.const 9)))
    (if (i32.eqz (call $path_filestat_get (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 9) (i32.const 3300)))
      (then unreachable)))

  ;; read a whole file (at most $max bytes) into $buf; returns the byte count, or -1
  (func $read_file (param $path i32) (param $plen i32) (param $buf i32) (param $max i32) (result i32)
    (local $fd i32) (local $n i32)
    (if (call $path_open (i32.const 3) (i32.const 0) (local.get $path) (local.get $plen)
                         (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 16))
      (then (return (i32.const -1))))
    (local.set $fd (i32.load (i32.const 16)))
    (i32.store (i32.const 0) (local.get $buf))
    (i32.store (i32.const 4) (local.get $max))
    (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (local.set $n (i32.load (i32.const 8)))
    (drop (call $fd_close (local.get $fd)))
    (local.get $n))

  ;; create or truncate a file and write $len bytes from $buf
  (func $write_file (param $path i32) (param $plen i32) (param $buf i32) (param $len i32)
    (local $fd i32)
    ;; oflags CREAT|TRUNC = 1|8 = 9, rights fd_write = 64
    (if (call $path_open (i32.const 3) (i32.const 0) (local.get $path) (local.get $plen)
                         (i32.const 9) (i64.const 64) (i64.const 0) (i32.const 0) (i32.const 16))
      (then unreachable))
    (local.set $fd (i32.load (i32.const 16)))
    (i32.store (i32.const 0) (local.get $buf))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (local.get $fd))))

  ;; write the decimal digits of $v at $p; returns the pointer after them
  (func $put_int (param $v i32) (param $p i32) (result i32)
    (local $len i32) (local $t i32) (local $q i32)
    (local.set $len (i32.const 1))
    (local.set $t (local.get $v))
    (block $counted
      (loop $count
        (br_if $counted (i32.lt_u (local.get $t) (i32.const 10)))
        (local.set $t (i32.div_u (local.get $t) (i32.const 10)))
        (local.set $len (i32.add (local.get $len) (i32.const 1)))
        (br $count)))
    (local.set $q (i32.add (local.get $p) (local.get $len)))
    (loop $digits
      (local.set $q (i32.sub (local.get $q) (i32.const 1)))
      (i32.store8 (local.get $q) (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.gt_u (local.get $v) (i32.const 0))))
    (i32.add (local.get $p) (local.get $len)))

  ;; copy $len bytes; returns the pointer after the copy
  (func $put_str (param $src i32) (param $len i32) (param $p i32) (result i32)
    (memory.copy (local.get $p) (local.get $src) (local.get $len))
    (i32.add (local.get $p) (local.get $len)))

  ;; append ",SUM" to the first line and ",<row sum>" (or ",NA") to every other line
  (func $transform (param $src i32) (param $n i32) (param $dst i32) (result i32)
    (local $i i32) (local $o i32) (local $c i32) (local $first i32)
    (local $total i32) (local $cur i32) (local $digits i32) (local $ok i32) (local $linelen i32)
    (local.set $first (i32.const 1))
    (local.set $ok (i32.const 1))
    (local.set $o (local.get $dst))
    (loop $scan
      ;; one step past the end acts as a final newline
      (if (i32.lt_u (local.get $i) (local.get $n))
        (then (local.set $c (i32.load8_u (i32.add (local.get $src) (local.get $i)))))
        (else (local.set $c (i32.const 10))))
      (if (i32.ne (local.get $c) (i32.const 13))
        (then
          (if (i32.eq (local.get $c) (i32.const 10))
            (then
              (if (i32.gt_u (local.get $linelen) (i32.const 0))
                (then
                  (i32.store8 (local.get $o) (i32.const 44))
                  (local.set $o (i32.add (local.get $o) (i32.const 1)))
                  (if (local.get $first)
                    (then
                      (local.set $o (call $put_str (i32.const 2160) (i32.const 3) (local.get $o)))
                      (local.set $first (i32.const 0)))
                    (else
                      (if (i32.eqz (local.get $digits)) (then (local.set $ok (i32.const 0))))
                      (local.set $total (i32.add (local.get $total) (local.get $cur)))
                      (if (local.get $ok)
                        (then (local.set $o (call $put_int (local.get $total) (local.get $o))))
                        (else (local.set $o (call $put_str (i32.const 2176) (i32.const 2) (local.get $o)))))))
                  (i32.store8 (local.get $o) (i32.const 10))
                  (local.set $o (i32.add (local.get $o) (i32.const 1)))))
              (local.set $total (i32.const 0))
              (local.set $cur (i32.const 0))
              (local.set $digits (i32.const 0))
              (local.set $ok (i32.const 1))
              (local.set $linelen (i32.const 0)))
            (else
              (i32.store8 (local.get $o) (local.get $c))
              (local.set $o (i32.add (local.get $o) (i32.const 1)))
              (local.set $linelen (i32.add (local.get $linelen) (i32.const 1)))
              (if (i32.eq (local.get $c) (i32.const 44))
                (then
                  (if (i32.eqz (local.get $digits)) (then (local.set $ok (i32.const 0))))
                  (local.set $total (i32.add (local.get $total) (local.get $cur)))
                  (local.set $cur (i32.const 0))
                  (local.set $digits (i32.const 0)))
                (else
                  (if (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57)))
                    (then
                      (local.set $cur (i32.add (i32.mul (local.get $cur) (i32.const 10)) (i32.sub (local.get $c) (i32.const 48))))
                      (local.set $digits (i32.const 1)))
                    (else
                      (if (i32.ne (local.get $c) (i32.const 32))
                        (then (local.set $ok (i32.const 0))))))))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $scan (i32.le_u (local.get $i) (local.get $n))))
    (i32.sub (local.get $o) (local.get $dst)))

  (func $main (export "_start")
    (local $n i32) (local $m i32)
    (call $remove_work)
    (drop (call $path_create_directory (i32.const 3) (i32.const 2048) (i32.const 9)))

    ;; copy rsc/data.csv into the work folder
    (local.set $n (call $read_file (i32.const 2144) (i32.const 12) (i32.const 8192) (i32.const 4096)))
    (call $write_file (i32.const 2064) (i32.const 18) (i32.const 8192) (local.get $n))

    ;; read the copy, add the SUM column, save it
    (local.set $n (call $read_file (i32.const 2064) (i32.const 18) (i32.const 16384) (i32.const 4096)))
    (local.set $m (call $transform (i32.const 16384) (local.get $n) (i32.const 24576)))
    (call $write_file (i32.const 2096) (i32.const 26) (i32.const 24576) (local.get $m))

    ;; read the revised file back and print it
    (local.set $n (call $read_file (i32.const 2096) (i32.const 26) (i32.const 32768) (i32.const 4096)))
    (call $print (i32.const 32768) (local.get $n))
    (call $remove_work))
)
