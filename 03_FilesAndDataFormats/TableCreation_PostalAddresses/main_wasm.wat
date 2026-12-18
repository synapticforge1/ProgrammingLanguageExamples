;; Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1: works in work_wasm/ on the preopened folder (fd 3, --dir .) (D82); removal retries (Windows can briefly hold a deleted file).
;; Record layout (127 bytes): 8 bytes id (big endian), 2 bytes text length (117), text: name 30, street 50, city 25, state 2, zip 10. The ids here are 1 and 2, so only the last id byte is written and read; the other 7 stay zero.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_seek"
    (func $fd_seek (param i32 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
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
  (import "wasi_snapshot_preview1" "proc_exit"
    (func $proc_exit (param i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 byte count, 16..19 opened fd, 24..31 new offset, 4096.. record buffer (127 bytes)
  (data (i32.const 2048) "work_wasm")                         ;; 9 bytes
  (data (i32.const 2064) "work_wasm/addresses.dat")            ;; 23 bytes
  (data (i32.const 2112) "Id       : ")                        ;; label, 11 bytes
  (data (i32.const 2128) "Name     : ")
  (data (i32.const 2144) "Street   : ")
  (data (i32.const 2160) "City     : ")
  (data (i32.const 2176) "State    : ")
  (data (i32.const 2192) "Zip Code : ")
  (data (i32.const 2208) "Database is corrupt\0a")             ;; 20 bytes
  (data (i32.const 2304) "FSF Inc.")                           ;; 8
  (data (i32.const 2320) "51 Franklin Street")                 ;; 18
  (data (i32.const 2352) "Boston")                             ;; 6
  (data (i32.const 2368) "MA")                                 ;; 2
  (data (i32.const 2384) "02110-1301")                         ;; 10
  (data (i32.const 2400) "The White House")                    ;; 15
  (data (i32.const 2432) "The Oval Office, 1600 Pennsylvania Avenue NW") ;; 44
  (data (i32.const 2480) "Washington")                         ;; 10
  (data (i32.const 2496) "DC")                                 ;; 2
  (data (i32.const 2512) "20500")                              ;; 5
  (data (i32.const 2528) "\0a")

  (func $print (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; print an unsigned number in decimal (digits are built backwards at 3400..3419)
  (func $put_int (param $n i32) (local $p i32)
    (local.set $p (i32.const 3420))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p) (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10))))
      (local.set $n (i32.div_u (local.get $n) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $n) (i32.const 0))))
    (call $print (local.get $p) (i32.sub (i32.const 3420) (local.get $p))))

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
        (drop (call $path_unlink_file (i32.const 3) (i32.const 2064) (i32.const 23)))
        (drop (call $path_remove_directory (i32.const 3) (i32.const 2048) (i32.const 9)))
        ;; the folder is gone when path_filestat_get fails
        (br_if $done (i32.ne (call $path_filestat_get (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 9) (i32.const 3300)) (i32.const 0)))
        (call $sleep20ms)
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $again (i32.lt_u (local.get $i) (i32.const 50)))))
    (if (i32.eqz (call $path_filestat_get (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 9) (i32.const 3300)))
      (then (call $proc_exit (i32.const 1)))))

  ;; copy src (srclen bytes) to dst padded with spaces to n bytes
  (func $pad (param $dst i32) (param $src i32) (param $srclen i32) (param $n i32) (local $i i32)
    (loop $next
      (i32.store8 (i32.add (local.get $dst) (local.get $i))
        (select
          (i32.load8_u (i32.add (local.get $src) (local.get $i)))
          (i32.const 32)
          (i32.lt_u (local.get $i) (local.get $srclen))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (local.get $n)))))

  ;; length without trailing spaces
  (func $trim (param $ptr i32) (param $len i32) (result i32)
    (block $done
      (loop $again
        (br_if $done (i32.eqz (local.get $len)))
        (br_if $done (i32.ne (i32.load8_u (i32.add (local.get $ptr) (i32.sub (local.get $len) (i32.const 1)))) (i32.const 32)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $again)))
    (local.get $len))

  ;; open work_wasm/addresses.dat with the given rights, result fd (stored at 16) or trap on error
  (func $open (param $oflags i32) (param $rights i64) (result i32)
    (if (i32.ne (call $path_open (i32.const 3) (i32.const 0) (i32.const 2064) (i32.const 23)
                      (local.get $oflags) (local.get $rights) (i64.const 0) (i32.const 0) (i32.const 16)) (i32.const 0))
      (then (unreachable)))
    (i32.load (i32.const 16)))

  (func $write_record (param $id i32)
        (param $np i32) (param $nl i32) (param $sp i32) (param $sl i32) (param $cp i32) (param $cl i32)
        (param $stp i32) (param $stl i32) (param $zp i32) (param $zl i32)
        (local $i i32) (local $fd i32)
    ;; 8 bytes id, big endian (ids are small: only the last byte is set)
    (local.set $i (i32.const 0))
    (loop $zero
      (i32.store8 (i32.add (i32.const 4096) (local.get $i)) (i32.const 0))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $zero (i32.lt_u (local.get $i) (i32.const 10))))
    (i32.store8 (i32.const 4103) (local.get $id))
    (i32.store8 (i32.const 4105) (i32.const 117))
    (call $pad (i32.const 4106) (local.get $np) (local.get $nl) (i32.const 30))
    (call $pad (i32.const 4136) (local.get $sp) (local.get $sl) (i32.const 50))
    (call $pad (i32.const 4186) (local.get $cp) (local.get $cl) (i32.const 25))
    (call $pad (i32.const 4211) (local.get $stp) (local.get $stl) (i32.const 2))
    (call $pad (i32.const 4213) (local.get $zp) (local.get $zl) (i32.const 10))
    ;; rights: fd_seek 4 + fd_write 64
    (local.set $fd (call $open (i32.const 0) (i64.const 68)))
    (drop (call $fd_seek (local.get $fd)
      (i64.extend_i32_u (i32.mul (i32.sub (local.get $id) (i32.const 1)) (i32.const 127)))
      (i32.const 0) (i32.const 24)))
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.const 127))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (local.get $fd))))

  ;; print one labelled field, trailing spaces dropped
  (func $field (param $label i32) (param $ptr i32) (param $len i32)
    (call $print (local.get $label) (i32.const 11))
    (call $print (local.get $ptr) (call $trim (local.get $ptr) (local.get $len)))
    (call $print (i32.const 2528) (i32.const 1)))

  (func $read_record (param $id i32) (local $fd i32) (local $i i32) (local $id2 i64)
    ;; rights: fd_read 2 + fd_seek 4
    (local.set $fd (call $open (i32.const 0) (i64.const 6)))
    (drop (call $fd_seek (local.get $fd)
      (i64.extend_i32_u (i32.mul (i32.sub (local.get $id) (i32.const 1)) (i32.const 127)))
      (i32.const 0) (i32.const 24)))
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.const 127))
    (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (local.get $fd)))
    (loop $idloop
      (local.set $id2 (i64.or (i64.shl (local.get $id2) (i64.const 8))
        (i64.load8_u (i32.add (i32.const 4096) (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $idloop (i32.lt_u (local.get $i) (i32.const 8))))
    (if (i64.ne (local.get $id2) (i64.extend_i32_u (local.get $id)))
      (then
        (call $print (i32.const 2208) (i32.const 20))
        (call $proc_exit (i32.const 1))))
    (call $print (i32.const 2112) (i32.const 11))
    (call $put_int (local.get $id))
    (call $print (i32.const 2528) (i32.const 1))
    (call $field (i32.const 2128) (i32.const 4106) (i32.const 30))
    (call $field (i32.const 2144) (i32.const 4136) (i32.const 50))
    (call $field (i32.const 2160) (i32.const 4186) (i32.const 25))
    (call $field (i32.const 2176) (i32.const 4211) (i32.const 2))
    (call $field (i32.const 2192) (i32.const 4213) (i32.const 10))
    (call $print (i32.const 2528) (i32.const 1)))

  (func $main (export "_start") (local $fd i32)
    (call $remove_work)
    (drop (call $path_create_directory (i32.const 3) (i32.const 2048) (i32.const 9)))
    ;; create the empty file: oflags CREAT = 1, rights fd_write = 64
    (local.set $fd (call $open (i32.const 1) (i64.const 64)))
    (drop (call $fd_close (local.get $fd)))

    ;; write the address records to the file
    (call $write_record (i32.const 1)
      (i32.const 2304) (i32.const 8) (i32.const 2320) (i32.const 18) (i32.const 2352) (i32.const 6)
      (i32.const 2368) (i32.const 2) (i32.const 2384) (i32.const 10))
    (call $write_record (i32.const 2)
      (i32.const 2400) (i32.const 15) (i32.const 2432) (i32.const 44) (i32.const 2480) (i32.const 10)
      (i32.const 2496) (i32.const 2) (i32.const 2512) (i32.const 5))

    ;; now read them back in reverse order and print them out
    (call $read_record (i32.const 2))
    (call $read_record (i32.const 1))
    (call $remove_work))
)
