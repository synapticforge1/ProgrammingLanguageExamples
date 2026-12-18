;; Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1 on the preopened directory ".": works in a fresh work_wasm/ folder (D82): copies
;; rsc/config.txt there, applies the four edits to that file in place, prints it back and removes work_wasm/ (retries removal:
;; Windows can briefly hold a deleted file). There is no regex library: the option pattern is matched by hand.
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_create_directory"
    (func $path_create_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_remove_directory"
    (func $path_remove_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_unlink_file"
    (func $path_unlink_file (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_filestat_get"
    (func $path_filestat_get (param i32 i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "poll_oneoff"
    (func $poll_oneoff (param i32 i32 i32 i32) (result i32)))

  ;; Memory layout:
  ;;   0..7 iovec   8..11 count result   12..15 opened fd
  ;;   256 "rsc/config.txt" (14)   288 "needspeeling" (12)   304 "seedsremoved" (12)   320 "numberofbananas" (15)
  ;;   344 "1024" (4)   352 "numberofstrawberries" (20)   376 "62000" (5)   384 "; " (2)
  ;;   416 "work_wasm" (9)   448 "work_wasm/config.txt" (20)   512.. clock subscription, 576.. events, 640 stat buffer
  ;;   4096..24575 output buffer   24576.. entry table, 32 bytes each:
  ;;     +0 kind (0 line, 1 option)  +4 text ptr  +8 text len  +12 value ptr  +16 value len  +20 has value  +24 disabled
  ;;   65536.. the file text   131072.. pool (cleaned lines and capitalised names)
  (memory (export "memory") 4)
  (data (i32.const 256) "rsc/config.txt")
  (data (i32.const 288) "needspeeling")
  (data (i32.const 304) "seedsremoved")
  (data (i32.const 320) "numberofbananas")
  (data (i32.const 344) "1024")
  (data (i32.const 352) "numberofstrawberries")
  (data (i32.const 376) "62000")
  (data (i32.const 384) "; ")
  (data (i32.const 416) "work_wasm")
  (data (i32.const 448) "work_wasm/config.txt")
  (global $out (mut i32) (i32.const 4096))
  (global $table i32 (i32.const 24576))
  (global $count (mut i32) (i32.const 0))
  (global $text i32 (i32.const 65536))
  (global $tlen (mut i32) (i32.const 0))
  (global $pool (mut i32) (i32.const 131072))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_bytes (param $p i32) (param $n i32)
    (local $i i32)
    (block $done
      (loop $lp
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $lp))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; Python's white space: space, \t \n \v \f \r
  (func $is_space (param $c i32) (result i32)
    (i32.or (i32.eq (local.get $c) (i32.const 32))
            (i32.and (i32.ge_u (local.get $c) (i32.const 9)) (i32.le_u (local.get $c) (i32.const 13)))))

  ;; \w for ASCII: letters, digits, underscore
  (func $is_word (param $c i32) (result i32)
    (i32.or
      (i32.or
        (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57)))
        (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90))))
      (i32.or
        (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122)))
        (i32.eq (local.get $c) (i32.const 95)))))

  ;; copy [p, p+n) into the pool in capitals; returns its address
  (func $upcopy (param $p i32) (param $n i32) (result i32)
    (local $dst i32) (local $i i32) (local $c i32)
    (local.set $dst (global.get $pool))
    (block $done
      (loop $lp
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $c (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122)))
          (then (local.set $c (i32.sub (local.get $c) (i32.const 32)))))
        (i32.store8 (i32.add (local.get $dst) (local.get $i)) (local.get $c))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $lp)))
    (global.set $pool (i32.add (local.get $dst) (local.get $n)))
    (local.get $dst))

  ;; index of the option named [p, p+n) (already in capitals), or -1
  (func $find (param $p i32) (param $n i32) (result i32)
    (local $i i32) (local $e i32) (local $k i32) (local $same i32)
    (block $notfound
      (loop $each
        (br_if $notfound (i32.ge_u (local.get $i) (global.get $count)))
        (local.set $e (i32.add (global.get $table) (i32.mul (local.get $i) (i32.const 32))))
        (if (i32.and (i32.eq (i32.load (local.get $e)) (i32.const 1))
                     (i32.eq (i32.load offset=8 (local.get $e)) (local.get $n)))
          (then
            (local.set $same (i32.const 1))
            (local.set $k (i32.const 0))
            (block $cmp_done
              (loop $cmp
                (br_if $cmp_done (i32.ge_u (local.get $k) (local.get $n)))
                (if (i32.ne (i32.load8_u (i32.add (i32.load offset=4 (local.get $e)) (local.get $k)))
                            (i32.load8_u (i32.add (local.get $p) (local.get $k))))
                  (then (local.set $same (i32.const 0)) (br $cmp_done)))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
                (br $cmp)))
            (if (local.get $same) (then (return (local.get $i))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $each)))
    (i32.const -1))

  (func $add (param $kind i32) (param $tp i32) (param $tl i32) (param $vp i32) (param $vl i32)
             (param $has i32) (param $dis i32)
    (local $e i32)
    (local.set $e (i32.add (global.get $table) (i32.mul (global.get $count) (i32.const 32))))
    (i32.store (local.get $e) (local.get $kind))
    (i32.store offset=4 (local.get $e) (local.get $tp))
    (i32.store offset=8 (local.get $e) (local.get $tl))
    (i32.store offset=12 (local.get $e) (local.get $vp))
    (i32.store offset=16 (local.get $e) (local.get $vl))
    (i32.store offset=20 (local.get $e) (local.get $has))
    (i32.store offset=24 (local.get $e) (local.get $dis))
    (global.set $count (i32.add (global.get $count) (i32.const 1))))

  ;; set_option: update the option (any case) or add it at the end
  (func $set_option (param $np i32) (param $nl i32) (param $vp i32) (param $vl i32)
                    (param $has i32) (param $dis i32)
    (local $up i32) (local $i i32) (local $e i32)
    (local.set $up (call $upcopy (local.get $np) (local.get $nl)))
    (local.set $i (call $find (local.get $up) (local.get $nl)))
    (if (i32.ge_s (local.get $i) (i32.const 0))
      (then
        (local.set $e (i32.add (global.get $table) (i32.mul (local.get $i) (i32.const 32))))
        (i32.store offset=12 (local.get $e) (local.get $vp))
        (i32.store offset=16 (local.get $e) (local.get $vl))
        (i32.store offset=20 (local.get $e) (local.get $has))
        (i32.store offset=24 (local.get $e) (local.get $dis)))
      (else
        (call $add (i32.const 1) (local.get $up) (local.get $nl) (local.get $vp) (local.get $vl)
                   (local.get $has) (local.get $dis)))))

  ;; parse_line for the bytes [p, p+n)
  (func $parse_line (param $p i32) (param $n i32)
    (local $lo i32) (local $hi i32) (local $i i32) (local $c i32)
    (local $clean i32) (local $cn i32)
    (local $j i32) (local $k i32) (local $m i32) (local $e i32)
    (local $dis i32) (local $matched i32) (local $up i32)
    (local.set $hi (local.get $n))
    ;; strip both ends
    (block $lead_done
      (loop $lead
        (br_if $lead_done (i32.ge_u (local.get $lo) (local.get $hi)))
        (br_if $lead_done (i32.eqz (call $is_space (i32.load8_u (i32.add (local.get $p) (local.get $lo))))))
        (local.set $lo (i32.add (local.get $lo) (i32.const 1)))
        (br $lead)))
    (block $trail_done
      (loop $trail
        (br_if $trail_done (i32.le_u (local.get $hi) (local.get $lo)))
        (br_if $trail_done (i32.eqz (call $is_space
          (i32.load8_u (i32.add (local.get $p) (i32.sub (local.get $hi) (i32.const 1)))))))
        (local.set $hi (i32.sub (local.get $hi) (i32.const 1)))
        (br $trail)))
    ;; keep printable ASCII (and white space) only, like Python's string.printable
    (local.set $clean (global.get $pool))
    (local.set $i (local.get $lo))
    (block $copy_done
      (loop $copy
        (br_if $copy_done (i32.ge_u (local.get $i) (local.get $hi)))
        (local.set $c (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (if (i32.or
              (i32.and (i32.ge_u (local.get $c) (i32.const 32)) (i32.lt_u (local.get $c) (i32.const 127)))
              (i32.and (i32.ge_u (local.get $c) (i32.const 9)) (i32.le_u (local.get $c) (i32.const 13))))
          (then
            (i32.store8 (i32.add (local.get $clean) (local.get $cn)) (local.get $c))
            (local.set $cn (i32.add (local.get $cn) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $copy)))
    (global.set $pool (i32.add (local.get $clean) (local.get $cn)))
    ;; match ^\s*(;*)\s*(\w+)(?:\s+(.+?))?\s*$ on the clean text
    (local.set $i (i32.const 0))
    (block $a_done
      (loop $a
        (br_if $a_done (i32.ge_u (local.get $i) (local.get $cn)))
        (br_if $a_done (i32.eqz (call $is_space (i32.load8_u (i32.add (local.get $clean) (local.get $i))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $a)))
    (local.set $j (local.get $i))
    (block $b_done
      (loop $b
        (br_if $b_done (i32.ge_u (local.get $j) (local.get $cn)))
        (br_if $b_done (i32.ne (i32.load8_u (i32.add (local.get $clean) (local.get $j))) (i32.const 59)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $b)))
    (local.set $dis (i32.gt_u (local.get $j) (local.get $i)))
    (local.set $i (local.get $j))
    (block $c_done
      (loop $cl
        (br_if $c_done (i32.ge_u (local.get $i) (local.get $cn)))
        (br_if $c_done (i32.eqz (call $is_space (i32.load8_u (i32.add (local.get $clean) (local.get $i))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $cl)))
    (local.set $k (local.get $i))
    (block $d_done
      (loop $d
        (br_if $d_done (i32.ge_u (local.get $k) (local.get $cn)))
        (br_if $d_done (i32.eqz (call $is_word (i32.load8_u (i32.add (local.get $clean) (local.get $k))))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $d)))
    (local.set $m (local.get $cn))
    (local.set $e (local.get $cn))
    (if (i32.gt_u (local.get $k) (local.get $i))
      (then
        (if (i32.eq (local.get $k) (local.get $cn))
          (then (local.set $matched (i32.const 1)))
          (else
            (if (call $is_space (i32.load8_u (i32.add (local.get $clean) (local.get $k))))
              (then
                (local.set $matched (i32.const 1))
                (local.set $m (local.get $k))
                (block $m_done
                  (loop $ml
                    (br_if $m_done (i32.ge_u (local.get $m) (local.get $cn)))
                    (br_if $m_done (i32.eqz (call $is_space (i32.load8_u (i32.add (local.get $clean) (local.get $m))))))
                    (local.set $m (i32.add (local.get $m) (i32.const 1)))
                    (br $ml)))
                (block $e_done
                  (loop $el
                    (br_if $e_done (i32.le_u (local.get $e) (local.get $m)))
                    (br_if $e_done (i32.eqz (call $is_space
                      (i32.load8_u (i32.add (local.get $clean) (i32.sub (local.get $e) (i32.const 1)))))))
                    (local.set $e (i32.sub (local.get $e) (i32.const 1)))
                    (br $el)))))))))
    (if (local.get $matched)
      (then
        (local.set $up (call $upcopy (i32.add (local.get $clean) (local.get $i)) (i32.sub (local.get $k) (local.get $i))))
        (if (i32.lt_s (call $find (local.get $up) (i32.sub (local.get $k) (local.get $i))) (i32.const 0))
          (then
            (call $add (i32.const 1) (local.get $up) (i32.sub (local.get $k) (local.get $i))
                       (i32.add (local.get $clean) (local.get $m)) (i32.sub (local.get $e) (local.get $m))
                       (i32.gt_u (local.get $e) (local.get $m)) (local.get $dis)))))
      (else
        ;; not an option: keep the line (right-stripped) unless it starts with ';'
        (if (i32.eqz (i32.and (i32.gt_u (local.get $cn) (i32.const 0))
                              (i32.eq (i32.load8_u (local.get $clean)) (i32.const 59))))
          (then
            (local.set $e (local.get $n))
            (block $r_done
              (loop $r
                (br_if $r_done (i32.eqz (local.get $e)))
                (br_if $r_done (i32.eqz (call $is_space
                  (i32.load8_u (i32.add (local.get $p) (i32.sub (local.get $e) (i32.const 1)))))))
                (local.set $e (i32.sub (local.get $e) (i32.const 1)))
                (br $r)))
            (call $add (i32.const 0) (local.get $p) (local.get $e) (i32.const 0) (i32.const 0)
                       (i32.const 0) (i32.const 0)))))))

  ;; sleep 20 ms with one relative clock subscription (poll_oneoff)
  (func $sleep20ms
    (i64.store (i32.const 512) (i64.const 0))          ;; userdata
    (i32.store8 (i32.const 520) (i32.const 0))         ;; tag: clock
    (i32.store (i32.const 528) (i32.const 1))          ;; clock id: monotonic
    (i64.store (i32.const 536) (i64.const 20000000))   ;; timeout in ns
    (i64.store (i32.const 544) (i64.const 0))          ;; precision
    (i32.store16 (i32.const 552) (i32.const 0))        ;; relative
    (drop (call $poll_oneoff (i32.const 512) (i32.const 576) (i32.const 1) (i32.const 608))))

  (func $work_gone (result i32)
    (i32.ne (call $path_filestat_get (i32.const 3) (i32.const 0) (i32.const 416) (i32.const 9) (i32.const 640))
            (i32.const 0)))

  ;; Remove the work folder, retrying (Windows can briefly hold a deleted file)
  (func $remove_work (local $i i32)
    (block $done
      (loop $again
        (drop (call $path_unlink_file (i32.const 3) (i32.const 448) (i32.const 20)))
        (drop (call $path_remove_directory (i32.const 3) (i32.const 416) (i32.const 9)))
        (br_if $done (call $work_gone))
        (call $sleep20ms)
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $again (i32.lt_u (local.get $i) (i32.const 50)))))
    (if (i32.eqz (call $work_gone))
      (then
        (drop (call $path_unlink_file (i32.const 3) (i32.const 448) (i32.const 20)))
        (drop (call $path_remove_directory (i32.const 3) (i32.const 416) (i32.const 9)))
        (if (i32.eqz (call $work_gone)) (then (unreachable))))))

  ;; read the file at path [p, p+n) (relative to fd 3) into the text area; sets $tlen
  (func $read_file (param $p i32) (param $n i32)
    (local $fd i32) (local $got i32)
    (global.set $tlen (i32.const 0))
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (local.get $p) (local.get $n) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (global.get $text) (global.get $tlen)))
        (i32.store (i32.const 4) (i32.sub (i32.const 65536) (global.get $tlen)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $got (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $got)))
        (global.set $tlen (i32.add (global.get $tlen) (local.get $got)))
        (br $read)))
    (drop (call $fd_close (local.get $fd))))

  ;; create or truncate the file at path [p, p+n) and write [d, d+len) to it (oflags CREAT|TRUNC = 9)
  (func $write_file (param $p i32) (param $n i32) (param $d i32) (param $len i32)
    (local $fd i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (local.get $p) (local.get $n) (i32.const 9)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (i32.store (i32.const 0) (local.get $d))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (local.get $fd))))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $p i32) (local $q i32) (local $end i32)
    (local $i i32) (local $e i32)
    ;; fresh work folder, a copy of rsc/config.txt in it, then read that copy
    (call $remove_work)
    (drop (call $path_create_directory (i32.const 3) (i32.const 416) (i32.const 9)))
    (call $read_file (i32.const 256) (i32.const 14))
    (call $write_file (i32.const 448) (i32.const 20) (global.get $text) (global.get $tlen))
    (call $read_file (i32.const 448) (i32.const 20))

    ;; one line at a time (a final newline does not start another line)
    (local.set $p (global.get $text))
    (local.set $end (i32.add (global.get $text) (global.get $tlen)))
    (block $done
      (loop $line
        (br_if $done (i32.ge_u (local.get $p) (local.get $end)))
        (local.set $q (local.get $p))
        (block $eol
          (loop $find
            (br_if $eol (i32.ge_u (local.get $q) (local.get $end)))
            (br_if $eol (i32.eq (i32.load8_u (local.get $q)) (i32.const 10)))
            (local.set $q (i32.add (local.get $q) (i32.const 1)))
            (br $find)))
        (call $parse_line (local.get $p) (i32.sub (local.get $q) (local.get $p)))
        (local.set $p (i32.add (local.get $q) (i32.const 1)))
        (br $line)))

    ;; the four edits
    (call $set_option (i32.const 288) (i32.const 12) (i32.const 0) (i32.const 0) (i32.const 0) (i32.const 1))
    (call $set_option (i32.const 304) (i32.const 12) (i32.const 0) (i32.const 0) (i32.const 0) (i32.const 0))
    (call $set_option (i32.const 320) (i32.const 15) (i32.const 344) (i32.const 4) (i32.const 1) (i32.const 0))
    (call $set_option (i32.const 352) (i32.const 20) (i32.const 376) (i32.const 5) (i32.const 1) (i32.const 0))

    ;; print every entry
    (block $out_done
      (loop $out
        (br_if $out_done (i32.ge_u (local.get $i) (global.get $count)))
        (local.set $e (i32.add (global.get $table) (i32.mul (local.get $i) (i32.const 32))))
        (if (i32.eq (i32.load (local.get $e)) (i32.const 1))
          (then
            (if (i32.load offset=24 (local.get $e))
              (then (call $put_bytes (i32.const 384) (i32.const 2))))
            (call $put_bytes (i32.load offset=4 (local.get $e)) (i32.load offset=8 (local.get $e)))
            (if (i32.load offset=20 (local.get $e))
              (then
                (call $putc (i32.const 32))
                (call $put_bytes (i32.load offset=12 (local.get $e)) (i32.load offset=16 (local.get $e))))))
          (else
            (call $put_bytes (i32.load offset=4 (local.get $e)) (i32.load offset=8 (local.get $e)))))
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $out)))
    ;; write the result over the work copy, read it back and print it
    (call $write_file (i32.const 448) (i32.const 20) (i32.const 4096) (i32.sub (global.get $out) (i32.const 4096)))
    (call $read_file (i32.const 448) (i32.const 20))
    (i32.store (i32.const 0) (global.get $text))
    (i32.store (i32.const 4) (global.get $tlen))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (call $remove_work)))
