;; Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Works on a copy of rsc/simdb.csv in work_wasm/ through WASI calls on the preopened folder (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
;; WebAssembly text format using WASI preview 1: a hand-written CSV reader and writer (quotes, doubled quotes, commas), argument parser and shlex-style line splitter.
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm -- -i < stdin.txt
(module
  (import "wasi_snapshot_preview1" "fd_write" (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read" (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close" (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_create_directory" (func $path_create_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_remove_directory" (func $path_remove_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_unlink_file" (func $path_unlink_file (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_filestat_get" (func $path_filestat_get (param i32 i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "poll_oneoff" (func $poll_oneoff (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "args_sizes_get" (func $args_sizes_get (param i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "args_get" (func $args_get (param i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get" (func $clock_time_get (param i32 i64 i32) (result i32)))
  (import "wasi_snapshot_preview1" "proc_exit" (func $proc_exit (param i32)))

  (memory (export "memory") 16)

  ;; Memory layout: 0..7 iovec, 8..11 count result, 12..15 opened fd, 16..23 clock, 64..127 filestat, 256 poll subscription,
  ;; 320 poll event, 352 event count, 384 argc, 388 argv size, 1024.. string constants (NUL-terminated),
  ;; 0x1000 argv pointers, 0x1400 argv strings, 0x2400 token pointers, 0x2500 field keys, 0x2600 field values,
  ;; 0x2700 unique keys, 0x2800 unique values, 0x3000 shlex token text, 0x10000 stdin (64 KB), 0x20000 database text,
  ;; 0x30000 new database text, 0x40000 output buffer, 0x50000 row table, 0x54000 field table, 0x5c000 sort order,
  ;; 0x60000 unescaped field text, 0x70000 fields text of the record being added, 0x71000 date text
  (global $ARGV_PTRS i32 (i32.const 4096))
  (global $ARGV_BUF i32 (i32.const 5120))
  (global $TOKS i32 (i32.const 9216))
  (global $FK i32 (i32.const 9472))
  (global $FV i32 (i32.const 9728))
  (global $UK i32 (i32.const 9984))
  (global $UV i32 (i32.const 10240))
  (global $TOKA i32 (i32.const 12288))
  (global $STDIN i32 (i32.const 65536))
  (global $DBTEXT i32 (i32.const 131072))
  (global $WBUF i32 (i32.const 196608))
  (global $OUT i32 (i32.const 262144))
  (global $ROWS i32 (i32.const 327680))
  (global $FIELDS i32 (i32.const 344064))
  (global $ORDER i32 (i32.const 376832))
  (global $ARENA i32 (i32.const 393216))
  (global $FBUF i32 (i32.const 458752))
  (global $DATEBUF i32 (i32.const 462848))

  ;; string constants
  (global $S_EMPTY i32 (i32.const 1024))
  (global $S_WORK i32 (i32.const 1025))
  (global $S_DB i32 (i32.const 1035))
  (global $S_SRC i32 (i32.const 1055))
  (global $S_C_ADD i32 (i32.const 1069))
  (global $S_C_REMOVE i32 (i32.const 1073))
  (global $S_C_PL i32 (i32.const 1080))
  (global $S_C_PT i32 (i32.const 1083))
  (global $S_C_PA i32 (i32.const 1086))
  (global $S_C_EXIT i32 (i32.const 1089))
  (global $S_O_d i32 (i32.const 1094))
  (global $S_O_desc i32 (i32.const 1097))
  (global $S_O_t i32 (i32.const 1111))
  (global $S_O_tag i32 (i32.const 1114))
  (global $S_O_D i32 (i32.const 1120))
  (global $S_O_date i32 (i32.const 1123))
  (global $S_O_f i32 (i32.const 1130))
  (global $S_O_field i32 (i32.const 1133))
  (global $S_O_i i32 (i32.const 1141))
  (global $S_O_inter i32 (i32.const 1144))
  (global $S_M_BANNER i32 (i32.const 1158))
  (global $S_M_PROMPT i32 (i32.const 1212))
  (global $S_M_EXITING i32 (i32.const 1221))
  (global $S_M_ADDED i32 (i32.const 1233))
  (global $S_M_ERR_D i32 (i32.const 1260))
  (global $S_M_ERR_T i32 (i32.const 1331))
  (global $S_M_NOTFOUND i32 (i32.const 1378))
  (global $S_M_NOT_PL i32 (i32.const 1399))
  (global $S_M_NOREC i32 (i32.const 1429))
  (global $S_M_NODISP i32 (i32.const 1448))
  (global $S_M_REM1 i32 (i32.const 1472))
  (global $S_M_REM2 i32 (i32.const 1499))
  (global $S_M_DATE i32 (i32.const 1502))
  (global $S_M_TAG i32 (i32.const 1510))
  (global $S_M_DESC i32 (i32.const 1517))
  (global $S_M_FIELDS i32 (i32.const 1525))
  (global $S_M_NL i32 (i32.const 1535))
  (global $S_M_INVALID i32 (i32.const 1537))
  (global $S_M_SEP i32 (i32.const 1563))
  (global $S_M_TAIL i32 (i32.const 1568))

  (data (i32.const 1024) "\00")
  (data (i32.const 1025) "work_wasm\00")
  (data (i32.const 1035) "work_wasm/simdb.csv\00")
  (data (i32.const 1055) "rsc/simdb.csv\00")
  (data (i32.const 1069) "add\00")
  (data (i32.const 1073) "remove\00")
  (data (i32.const 1080) "pl\00")
  (data (i32.const 1083) "pt\00")
  (data (i32.const 1086) "pa\00")
  (data (i32.const 1089) "exit\00")
  (data (i32.const 1094) "-d\00")
  (data (i32.const 1097) "--description\00")
  (data (i32.const 1111) "-t\00")
  (data (i32.const 1114) "--tag\00")
  (data (i32.const 1120) "-D\00")
  (data (i32.const 1123) "--date\00")
  (data (i32.const 1130) "-f\00")
  (data (i32.const 1133) "--field\00")
  (data (i32.const 1141) "-i\00")
  (data (i32.const 1144) "--interactive\00")
  (data (i32.const 1158) "--- SimDB Interactive Mode (Type 'exit' to quit) ---\0a\00")
  (data (i32.const 1212) "\0asimdb> \00")
  (data (i32.const 1221) "Exiting...\0a\00")
  (data (i32.const 1233) "Added record to simdb.csv\0a\00")
  (data (i32.const 1260) "Error: -d (description) is required to identify the record to remove.\0a\00")
  (data (i32.const 1331) "Error: -t (tag) is required for this command.\0a\00")
  (data (i32.const 1378) "Database not found.\0a\00")
  (data (i32.const 1399) "Database empty or not found.\0a\00")
  (data (i32.const 1429) "No records found.\0a\00")
  (data (i32.const 1448) "No records to display.\0a\00")
  (data (i32.const 1472) "Removed records matching \22\00")
  (data (i32.const 1499) "\22\0a\00")
  (data (i32.const 1502) "\0aDate: \00")
  (data (i32.const 1510) "\0aTag: \00")
  (data (i32.const 1517) "\0aDesc: \00")
  (data (i32.const 1525) "\0aFields: \00")
  (data (i32.const 1535) "\0a\00")
  (data (i32.const 1537) "simdb: invalid arguments\0a\00")
  (data (i32.const 1563) "': '\00")
  (data (i32.const 1568) "+00:00\00")
;; strings end at 1575

  (global $outpos (mut i32) (i32.const 0))
  (global $nrows (mut i32) (i32.const 0))
  (global $nfields (mut i32) (i32.const 0))
  (global $arena (mut i32) (i32.const 0))
  (global $fstart (mut i32) (i32.const 0))
  (global $rowfirst (mut i32) (i32.const 0))
  (global $wpos (mut i32) (i32.const 0))
  (global $fpos (mut i32) (i32.const 0))
  (global $ntok (mut i32) (i32.const 0))
  (global $tpos (mut i32) (i32.const 0))
  (global $tstart (mut i32) (i32.const 0))
  ;; parsed arguments: command 0 pa, 1 add, 2 remove, 3 pl, 4 pt, 5 exit
  (global $a_cmd (mut i32) (i32.const 0))
  (global $a_desc (mut i32) (i32.const 0))
  (global $a_tag (mut i32) (i32.const 0))
  (global $a_date (mut i32) (i32.const 0))
  (global $a_nf (mut i32) (i32.const 0))
  (global $a_inter (mut i32) (i32.const 0))

  ;; ---------- strings ----------
  (func $strlen (param $p i32) (result i32)
    (local $n i32)
    (loop $l
      (if (i32.load8_u (i32.add (local.get $p) (local.get $n)))
        (then (local.set $n (i32.add (local.get $n) (i32.const 1))) (br $l))))
    (local.get $n))

  ;; byte-order comparison of two NUL-terminated strings: negative, 0 or positive
  (func $strcmp (param $a i32) (param $b i32) (result i32)
    (local $x i32) (local $y i32)
    (loop $l
      (local.set $x (i32.load8_u (local.get $a)))
      (local.set $y (i32.load8_u (local.get $b)))
      (if (i32.ne (local.get $x) (local.get $y)) (then (return (i32.sub (local.get $x) (local.get $y)))))
      (if (i32.eqz (local.get $x)) (then (return (i32.const 0))))
      (local.set $a (i32.add (local.get $a) (i32.const 1)))
      (local.set $b (i32.add (local.get $b) (i32.const 1)))
      (br $l))
    (i32.const 0))

  (func $streq (param $a i32) (param $b i32) (result i32)
    (i32.eqz (call $strcmp (local.get $a) (local.get $b))))

  (func $is2 (param $s i32) (param $a i32) (param $b i32) (result i32)
    (i32.or (call $streq (local.get $s) (local.get $a)) (call $streq (local.get $s) (local.get $b))))

  ;; ---------- output ----------
  (func $flush
    (if (global.get $outpos)
      (then
        (i32.store (i32.const 0) (global.get $OUT))
        (i32.store (i32.const 4) (global.get $outpos))
        (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
        (global.set $outpos (i32.const 0)))))

  (func $putc (param $c i32)
    (if (i32.ge_u (global.get $outpos) (i32.const 60000)) (then (call $flush)))
    (i32.store8 (i32.add (global.get $OUT) (global.get $outpos)) (local.get $c))
    (global.set $outpos (i32.add (global.get $outpos) (i32.const 1))))

  ;; print a NUL-terminated string
  (func $putz (param $p i32)
    (local $c i32)
    (loop $l
      (local.set $c (i32.load8_u (local.get $p)))
      (if (local.get $c)
        (then (call $putc (local.get $c)) (local.set $p (i32.add (local.get $p) (i32.const 1))) (br $l)))))

  (func $eputz (param $p i32)
    (i32.store (i32.const 0) (local.get $p))
    (i32.store (i32.const 4) (call $strlen (local.get $p)))
    (drop (call $fd_write (i32.const 2) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; ---------- files (the preopened folder is fd 3) ----------
  (func $exists (param $path i32) (result i32)
    (i32.eqz (call $path_filestat_get (i32.const 3) (i32.const 0) (local.get $path) (call $strlen (local.get $path)) (i32.const 64))))

  ;; read a whole file to $dst (at most $max bytes); returns the length, or -1
  (func $read_file (param $path i32) (param $dst i32) (param $max i32) (result i32)
    (local $fd i32) (local $len i32) (local $n i32)
    (if (call $path_open (i32.const 3) (i32.const 0) (local.get $path) (call $strlen (local.get $path))
                         (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 12))
      (then (return (i32.const -1))))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $rd
        (i32.store (i32.const 0) (i32.add (local.get $dst) (local.get $len)))
        (i32.store (i32.const 4) (i32.sub (local.get $max) (local.get $len)))
        (br_if $eof (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (local.set $len (i32.add (local.get $len) (local.get $n)))
        (br $rd)))
    (drop (call $fd_close (local.get $fd)))
    (local.get $len))

  ;; create or truncate a file and write $len bytes from $src
  (func $write_file (param $path i32) (param $src i32) (param $len i32)
    (local $fd i32)
    ;; oflags create|truncate = 9, rights fd_write = 64
    (if (call $path_open (i32.const 3) (i32.const 0) (local.get $path) (call $strlen (local.get $path))
                         (i32.const 9) (i64.const 64) (i64.const 0) (i32.const 0) (i32.const 12))
      (then (return)))
    (local.set $fd (i32.load (i32.const 12)))
    (i32.store (i32.const 0) (local.get $src))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (local.get $fd))))

  ;; Sleep 20 ms with a monotonic-clock subscription of poll_oneoff.
  (func $sleep20
    (i64.store (i32.const 256) (i64.const 0))          ;; userdata
    (i32.store8 (i32.const 264) (i32.const 0))         ;; tag: clock
    (i32.store (i32.const 272) (i32.const 1))          ;; clock id: monotonic
    (i64.store (i32.const 280) (i64.const 20000000))   ;; timeout in ns
    (i64.store (i32.const 288) (i64.const 0))          ;; precision
    (i32.store16 (i32.const 296) (i32.const 0))        ;; flags: relative
    (drop (call $poll_oneoff (i32.const 256) (i32.const 320) (i32.const 1) (i32.const 352))))

  ;; Remove the database and the work folder, retrying up to 50 times with a 20 ms sleep until the folder is gone
  ;; (Windows can briefly hold a deleted file); then one last removal that exits with status 1 on failure.
  (func $remove_work
    (local $i i32)
    (loop $again
      (drop (call $path_unlink_file (i32.const 3) (global.get $S_DB) (call $strlen (global.get $S_DB))))
      (drop (call $path_remove_directory (i32.const 3) (global.get $S_WORK) (call $strlen (global.get $S_WORK))))
      (if (call $exists (global.get $S_WORK))
        (then
          (call $sleep20)
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $again (i32.lt_u (local.get $i) (i32.const 50))))))
    (if (call $exists (global.get $S_WORK))
      (then
        (drop (call $path_unlink_file (i32.const 3) (global.get $S_DB) (call $strlen (global.get $S_DB))))
        (if (call $path_remove_directory (i32.const 3) (global.get $S_WORK) (call $strlen (global.get $S_WORK)))
          (then (call $proc_exit (i32.const 1)))))))

  ;; ---------- CSV reader: fields are copied unescaped into the arena, NUL-terminated ----------
  (func $arena_put (param $c i32)
    (i32.store8 (global.get $arena) (local.get $c))
    (global.set $arena (i32.add (global.get $arena) (i32.const 1))))

  (func $end_field
    (call $arena_put (i32.const 0))
    (i32.store (i32.add (global.get $FIELDS) (i32.shl (global.get $nfields) (i32.const 3))) (global.get $fstart))
    (i32.store (i32.add (global.get $FIELDS) (i32.add (i32.shl (global.get $nfields) (i32.const 3)) (i32.const 4)))
               (i32.sub (i32.sub (global.get $arena) (global.get $fstart)) (i32.const 1)))
    (global.set $nfields (i32.add (global.get $nfields) (i32.const 1)))
    (global.set $fstart (global.get $arena)))

  (func $end_row
    (i32.store (i32.add (global.get $ROWS) (i32.shl (global.get $nrows) (i32.const 3))) (global.get $rowfirst))
    (i32.store (i32.add (global.get $ROWS) (i32.add (i32.shl (global.get $nrows) (i32.const 3)) (i32.const 4)))
               (i32.sub (global.get $nfields) (global.get $rowfirst)))
    (global.set $nrows (i32.add (global.get $nrows) (i32.const 1)))
    (global.set $rowfirst (global.get $nfields)))

  ;; parse the $len bytes at $src into the row and field tables
  (func $parse_csv (param $src i32) (param $len i32)
    (local $i i32) (local $c i32) (local $inq i32) (local $any i32)
    (global.set $nrows (i32.const 0))
    (global.set $nfields (i32.const 0))
    (global.set $rowfirst (i32.const 0))
    (global.set $arena (global.get $ARENA))
    (global.set $fstart (global.get $ARENA))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (if (local.get $inq)
          (then
            (if (i32.eq (local.get $c) (i32.const 34))
              (then
                (if (i32.and (i32.lt_u (i32.add (local.get $i) (i32.const 1)) (local.get $len))
                             (i32.eq (i32.load8_u (i32.add (local.get $src) (i32.add (local.get $i) (i32.const 1)))) (i32.const 34)))
                  (then (call $arena_put (i32.const 34)) (local.set $i (i32.add (local.get $i) (i32.const 1))))
                  (else (local.set $inq (i32.const 0)))))
              (else (call $arena_put (local.get $c)))))
          (else
            (if (i32.eq (local.get $c) (i32.const 34))
              (then (local.set $inq (i32.const 1)) (local.set $any (i32.const 1)))
              (else
                (if (i32.eq (local.get $c) (i32.const 44))
                  (then (call $end_field) (local.set $any (i32.const 1)))
                  (else
                    (if (i32.or (i32.eq (local.get $c) (i32.const 10)) (i32.eq (local.get $c) (i32.const 13)))
                      (then
                        (if (i32.and (i32.eq (local.get $c) (i32.const 13))
                                     (i32.and (i32.lt_u (i32.add (local.get $i) (i32.const 1)) (local.get $len))
                                              (i32.eq (i32.load8_u (i32.add (local.get $src) (i32.add (local.get $i) (i32.const 1)))) (i32.const 10))))
                          (then (local.set $i (i32.add (local.get $i) (i32.const 1)))))
                        (if (i32.or (local.get $any) (i32.ne (global.get $arena) (global.get $fstart)))
                          (then (call $end_field) (call $end_row)))
                        (local.set $any (i32.const 0)))
                      (else
                        (call $arena_put (local.get $c))
                        (local.set $any (i32.const 1))))))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (i32.or (local.get $any) (i32.ne (global.get $arena) (global.get $fstart)))
      (then (call $end_field) (call $end_row))))

  ;; number of fields of a row
  (func $rowlen (param $row i32) (result i32)
    (i32.load (i32.add (global.get $ROWS) (i32.add (i32.shl (local.get $row) (i32.const 3)) (i32.const 4)))))

  ;; field $i of row $row, or the empty string when the row is shorter
  (func $fld (param $row i32) (param $i i32) (result i32)
    (if (i32.ge_u (local.get $i) (call $rowlen (local.get $row))) (then (return (global.get $S_EMPTY))))
    (i32.load (i32.add (global.get $FIELDS)
      (i32.shl (i32.add (i32.load (i32.add (global.get $ROWS) (i32.shl (local.get $row) (i32.const 3)))) (local.get $i)) (i32.const 3)))))

  ;; load the database and parse it
  (func $load
    (local $n i32)
    (local.set $n (call $read_file (global.get $S_DB) (global.get $DBTEXT) (i32.const 65536)))
    (if (i32.lt_s (local.get $n) (i32.const 0)) (then (local.set $n (i32.const 0))))
    (call $parse_csv (global.get $DBTEXT) (local.get $n)))

  ;; ---------- CSV writer into the new-text buffer ----------
  (func $wput (param $c i32)
    (i32.store8 (i32.add (global.get $WBUF) (global.get $wpos)) (local.get $c))
    (global.set $wpos (i32.add (global.get $wpos) (i32.const 1))))

  ;; one field, quoted when it holds a comma, a quote, CR or LF
  (func $csv_field (param $p i32)
    (local $q i32) (local $c i32) (local $s i32)
    (local.set $s (local.get $p))
    (loop $scan
      (local.set $c (i32.load8_u (local.get $s)))
      (if (local.get $c)
        (then
          (if (i32.or (i32.or (i32.eq (local.get $c) (i32.const 44)) (i32.eq (local.get $c) (i32.const 34)))
                      (i32.or (i32.eq (local.get $c) (i32.const 10)) (i32.eq (local.get $c) (i32.const 13))))
            (then (local.set $q (i32.const 1))))
          (local.set $s (i32.add (local.get $s) (i32.const 1)))
          (br $scan))))
    (if (local.get $q) (then (call $wput (i32.const 34))))
    (loop $copy
      (local.set $c (i32.load8_u (local.get $p)))
      (if (local.get $c)
        (then
          (if (i32.and (local.get $q) (i32.eq (local.get $c) (i32.const 34))) (then (call $wput (i32.const 34))))
          (call $wput (local.get $c))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $copy))))
    (if (local.get $q) (then (call $wput (i32.const 34)))))

  (func $csv_row (param $row i32)
    (local $k i32)
    (loop $f
      (if (i32.lt_u (local.get $k) (call $rowlen (local.get $row)))
        (then
          (if (local.get $k) (then (call $wput (i32.const 44))))
          (call $csv_field (call $fld (local.get $row) (local.get $k)))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $f))))
    (call $wput (i32.const 10)))

  ;; ---------- records ----------
  (func $print_record (param $row i32)
    (call $putz (global.get $S_M_DATE)) (call $putz (call $fld (local.get $row) (i32.const 3)))
    (call $putz (global.get $S_M_TAG)) (call $putz (call $fld (local.get $row) (i32.const 1)))
    (call $putz (global.get $S_M_DESC)) (call $putz (call $fld (local.get $row) (i32.const 0)))
    (call $putz (global.get $S_M_FIELDS)) (call $putz (call $fld (local.get $row) (i32.const 2)))
    (call $putz (global.get $S_M_NL)))

  (func $fput (param $c i32)
    (i32.store8 (i32.add (global.get $FBUF) (global.get $fpos)) (local.get $c))
    (global.set $fpos (i32.add (global.get $fpos) (i32.const 1))))

  (func $fputz (param $p i32)
    (local $c i32)
    (loop $l
      (local.set $c (i32.load8_u (local.get $p)))
      (if (local.get $c)
        (then (call $fput (local.get $c)) (local.set $p (i32.add (local.get $p) (i32.const 1))) (br $l)))))

  ;; build "{'k': 'v', ...}" in FBUF; a Python dict: a repeated key keeps its first place and takes the last value
  (func $build_fields
    (local $i i32) (local $j i32) (local $un i32) (local $found i32) (local $key i32) (local $val i32)
    (block $done
      (loop $each
        (br_if $done (i32.ge_u (local.get $i) (global.get $a_nf)))
        (local.set $key (i32.load (i32.add (global.get $FK) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $val (i32.load (i32.add (global.get $FV) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $found (i32.const 0))
        (local.set $j (i32.const 0))
        (loop $scan
          (if (i32.lt_u (local.get $j) (local.get $un))
            (then
              (if (call $streq (i32.load (i32.add (global.get $UK) (i32.shl (local.get $j) (i32.const 2)))) (local.get $key))
                (then
                  (i32.store (i32.add (global.get $UV) (i32.shl (local.get $j) (i32.const 2))) (local.get $val))
                  (local.set $found (i32.const 1))))
              (local.set $j (i32.add (local.get $j) (i32.const 1)))
              (br $scan))))
        (if (i32.eqz (local.get $found))
          (then
            (i32.store (i32.add (global.get $UK) (i32.shl (local.get $un) (i32.const 2))) (local.get $key))
            (i32.store (i32.add (global.get $UV) (i32.shl (local.get $un) (i32.const 2))) (local.get $val))
            (local.set $un (i32.add (local.get $un) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $each)))
    (global.set $fpos (i32.const 0))
    (call $fput (i32.const 123))
    (local.set $j (i32.const 0))
    (loop $emit
      (if (i32.lt_u (local.get $j) (local.get $un))
        (then
          (if (local.get $j) (then (call $fput (i32.const 44)) (call $fput (i32.const 32))))
          (call $fput (i32.const 39))
          (call $fputz (i32.load (i32.add (global.get $UK) (i32.shl (local.get $j) (i32.const 2)))))
          (call $fputz (global.get $S_M_SEP))
          (call $fputz (i32.load (i32.add (global.get $UV) (i32.shl (local.get $j) (i32.const 2)))))
          (call $fput (i32.const 39))
          (local.set $j (i32.add (local.get $j) (i32.const 1)))
          (br $emit))))
    (call $fput (i32.const 125))
    (call $fput (i32.const 0)))

  ;; ---------- commands ----------
  (func $do_add
    (local $n i32)
    (call $build_fields)
    (local.set $n (call $read_file (global.get $S_DB) (global.get $DBTEXT) (i32.const 65536)))
    (if (i32.lt_s (local.get $n) (i32.const 0)) (then (local.set $n (i32.const 0))))
    (memory.copy (global.get $WBUF) (global.get $DBTEXT) (local.get $n))
    (global.set $wpos (local.get $n))
    (call $csv_field (global.get $a_desc)) (call $wput (i32.const 44))
    (call $csv_field (global.get $a_tag)) (call $wput (i32.const 44))
    (call $csv_field (global.get $FBUF)) (call $wput (i32.const 44))
    (call $csv_field (global.get $a_date)) (call $wput (i32.const 10))
    (call $write_file (global.get $S_DB) (global.get $WBUF) (global.get $wpos))
    (call $putz (global.get $S_M_ADDED)))

  (func $do_remove
    (local $r i32)
    (if (i32.eqz (i32.load8_u (global.get $a_desc)))
      (then (call $putz (global.get $S_M_ERR_D)) (return)))
    (if (i32.eqz (call $exists (global.get $S_DB)))
      (then (call $putz (global.get $S_M_NOTFOUND)) (return)))
    (call $load)
    (global.set $wpos (i32.const 0))
    (loop $each
      (if (i32.lt_u (local.get $r) (global.get $nrows))
        (then
          (if (i32.eqz (call $streq (call $fld (local.get $r) (i32.const 0)) (global.get $a_desc)))
            (then (call $csv_row (local.get $r))))
          (local.set $r (i32.add (local.get $r) (i32.const 1)))
          (br $each))))
    (call $write_file (global.get $S_DB) (global.get $WBUF) (global.get $wpos))
    (call $putz (global.get $S_M_REM1)) (call $putz (global.get $a_desc)) (call $putz (global.get $S_M_REM2)))

  (func $do_pl
    (if (i32.eqz (call $exists (global.get $S_DB)))
      (then (call $putz (global.get $S_M_NOT_PL)) (return)))
    (call $load)
    (if (global.get $nrows)
      (then (call $print_record (i32.sub (global.get $nrows) (i32.const 1))))
      (else (call $putz (global.get $S_M_NOREC)))))

  (func $do_pt
    (local $r i32)
    (if (i32.eqz (i32.load8_u (global.get $a_tag)))
      (then (call $putz (global.get $S_M_ERR_T)) (return)))
    (if (i32.eqz (call $exists (global.get $S_DB)))
      (then (call $putz (global.get $S_M_NOTFOUND)) (return)))
    (call $load)
    (loop $each
      (if (i32.lt_u (local.get $r) (global.get $nrows))
        (then
          (if (i32.and (i32.gt_u (call $rowlen (local.get $r)) (i32.const 1))
                       (call $streq (call $fld (local.get $r) (i32.const 1)) (global.get $a_tag)))
            (then (call $print_record (local.get $r))))
          (local.set $r (i32.add (local.get $r) (i32.const 1)))
          (br $each)))))

  (func $do_pa
    (local $r i32) (local $m i32) (local $i i32) (local $j i32) (local $key i32)
    (if (i32.eqz (call $exists (global.get $S_DB)))
      (then (call $putz (global.get $S_M_NOTFOUND)) (return)))
    (call $load)
    (loop $pick
      (if (i32.lt_u (local.get $r) (global.get $nrows))
        (then
          (if (i32.ge_u (call $rowlen (local.get $r)) (i32.const 4))
            (then
              (i32.store (i32.add (global.get $ORDER) (i32.shl (local.get $m) (i32.const 2))) (local.get $r))
              (local.set $m (i32.add (local.get $m) (i32.const 1)))))
          (local.set $r (i32.add (local.get $r) (i32.const 1)))
          (br $pick))))
    (if (i32.eqz (local.get $m))
      (then (call $putz (global.get $S_M_NODISP)) (return)))
    ;; insertion sort of the row numbers by date: stable
    (local.set $i (i32.const 1))
    (loop $outer
      (if (i32.lt_u (local.get $i) (local.get $m))
        (then
          (local.set $key (i32.load (i32.add (global.get $ORDER) (i32.shl (local.get $i) (i32.const 2)))))
          (local.set $j (i32.sub (local.get $i) (i32.const 1)))
          (block $placed
            (loop $inner
              (br_if $placed (i32.lt_s (local.get $j) (i32.const 0)))
              (br_if $placed (i32.le_s
                (call $strcmp
                  (call $fld (i32.load (i32.add (global.get $ORDER) (i32.shl (local.get $j) (i32.const 2)))) (i32.const 3))
                  (call $fld (local.get $key) (i32.const 3)))
                (i32.const 0)))
              (i32.store (i32.add (global.get $ORDER) (i32.shl (i32.add (local.get $j) (i32.const 1)) (i32.const 2)))
                         (i32.load (i32.add (global.get $ORDER) (i32.shl (local.get $j) (i32.const 2)))))
              (local.set $j (i32.sub (local.get $j) (i32.const 1)))
              (br $inner)))
          (i32.store (i32.add (global.get $ORDER) (i32.shl (i32.add (local.get $j) (i32.const 1)) (i32.const 2))) (local.get $key))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $outer))))
    (local.set $i (i32.const 0))
    (loop $show
      (if (i32.lt_u (local.get $i) (local.get $m))
        (then
          (call $print_record (i32.load (i32.add (global.get $ORDER) (i32.shl (local.get $i) (i32.const 2)))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $show)))))

  ;; ---------- the clock: YYYY-MM-DDTHH:MM:SS.000000+00:00 into DATEBUF ----------
  (func $leap (param $y i32) (result i32)
    (i32.or
      (i32.and (i32.eqz (i32.rem_u (local.get $y) (i32.const 4))) (i32.ne (i32.rem_u (local.get $y) (i32.const 100)) (i32.const 0)))
      (i32.eqz (i32.rem_u (local.get $y) (i32.const 400)))))

  (func $dim (param $y i32) (param $m i32) (result i32)
    (if (i32.eq (local.get $m) (i32.const 2)) (then (return (i32.add (i32.const 28) (call $leap (local.get $y))))))
    (if (i32.or (i32.or (i32.eq (local.get $m) (i32.const 4)) (i32.eq (local.get $m) (i32.const 6)))
                (i32.or (i32.eq (local.get $m) (i32.const 9)) (i32.eq (local.get $m) (i32.const 11))))
      (then (return (i32.const 30))))
    (i32.const 31))

  ;; zero-padded decimal of width $w at $p; returns the pointer after it
  (func $put_num (param $p i32) (param $v i32) (param $w i32) (result i32)
    (local $k i32)
    (local.set $k (local.get $w))
    (loop $digits
      (local.set $k (i32.sub (local.get $k) (i32.const 1)))
      (i32.store8 (i32.add (local.get $p) (local.get $k))
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (local.get $k)))
    (i32.add (local.get $p) (local.get $w)))

  (func $now_text
    (local $secs i32) (local $days i32) (local $rem i32) (local $y i32) (local $m i32) (local $p i32)
    (drop (call $clock_time_get (i32.const 0) (i64.const 1000) (i32.const 16)))
    (local.set $secs (i32.wrap_i64 (i64.div_u (i64.load (i32.const 16)) (i64.const 1000000000))))
    (local.set $days (i32.div_u (local.get $secs) (i32.const 86400)))
    (local.set $rem (i32.rem_u (local.get $secs) (i32.const 86400)))
    (local.set $y (i32.const 1970))
    (loop $years
      (if (i32.ge_u (local.get $days) (i32.add (i32.const 365) (call $leap (local.get $y))))
        (then
          (local.set $days (i32.sub (local.get $days) (i32.add (i32.const 365) (call $leap (local.get $y)))))
          (local.set $y (i32.add (local.get $y) (i32.const 1)))
          (br $years))))
    (local.set $m (i32.const 1))
    (loop $months
      (if (i32.ge_u (local.get $days) (call $dim (local.get $y) (local.get $m)))
        (then
          (local.set $days (i32.sub (local.get $days) (call $dim (local.get $y) (local.get $m))))
          (local.set $m (i32.add (local.get $m) (i32.const 1)))
          (br $months))))
    (local.set $p (global.get $DATEBUF))
    (local.set $p (call $put_num (local.get $p) (local.get $y) (i32.const 4)))
    (i32.store8 (local.get $p) (i32.const 45)) (local.set $p (i32.add (local.get $p) (i32.const 1)))
    (local.set $p (call $put_num (local.get $p) (local.get $m) (i32.const 2)))
    (i32.store8 (local.get $p) (i32.const 45)) (local.set $p (i32.add (local.get $p) (i32.const 1)))
    (local.set $p (call $put_num (local.get $p) (i32.add (local.get $days) (i32.const 1)) (i32.const 2)))
    (i32.store8 (local.get $p) (i32.const 84)) (local.set $p (i32.add (local.get $p) (i32.const 1)))
    (local.set $p (call $put_num (local.get $p) (i32.div_u (local.get $rem) (i32.const 3600)) (i32.const 2)))
    (i32.store8 (local.get $p) (i32.const 58)) (local.set $p (i32.add (local.get $p) (i32.const 1)))
    (local.set $p (call $put_num (local.get $p) (i32.div_u (i32.rem_u (local.get $rem) (i32.const 3600)) (i32.const 60)) (i32.const 2)))
    (i32.store8 (local.get $p) (i32.const 58)) (local.set $p (i32.add (local.get $p) (i32.const 1)))
    (local.set $p (call $put_num (local.get $p) (i32.rem_u (local.get $rem) (i32.const 60)) (i32.const 2)))
    (i32.store8 (local.get $p) (i32.const 46)) (local.set $p (i32.add (local.get $p) (i32.const 1)))
    (local.set $p (call $put_num (local.get $p) (i32.const 0) (i32.const 6)))
    (memory.copy (local.get $p) (global.get $S_M_TAIL) (i32.const 7)))

  ;; returns false (0) when the session should end
  (func $run_logic (result i32)
    (if (i32.eq (global.get $a_cmd) (i32.const 5))
      (then (call $putz (global.get $S_M_EXITING)) (return (i32.const 0))))
    (if (i32.eq (global.get $a_cmd) (i32.const 1))
      (then
        (if (i32.eqz (i32.load8_u (global.get $a_date)))
          (then (call $now_text) (global.set $a_date (global.get $DATEBUF))))
        (call $do_add)))
    (if (i32.eq (global.get $a_cmd) (i32.const 2)) (then (call $do_remove)))
    (if (i32.eq (global.get $a_cmd) (i32.const 3)) (then (call $do_pl)))
    (if (i32.eq (global.get $a_cmd) (i32.const 4)) (then (call $do_pt)))
    (if (i32.eqz (global.get $a_cmd)) (then (call $do_pa)))
    (i32.const 1))

  ;; ---------- arguments ----------
  (func $tok (param $t i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $t) (i32.shl (local.get $i) (i32.const 2)))))

  ;; command number of a word, or -1
  (func $cmd_id (param $s i32) (result i32)
    (if (call $streq (local.get $s) (global.get $S_C_PA)) (then (return (i32.const 0))))
    (if (call $streq (local.get $s) (global.get $S_C_ADD)) (then (return (i32.const 1))))
    (if (call $streq (local.get $s) (global.get $S_C_REMOVE)) (then (return (i32.const 2))))
    (if (call $streq (local.get $s) (global.get $S_C_PL)) (then (return (i32.const 3))))
    (if (call $streq (local.get $s) (global.get $S_C_PT)) (then (return (i32.const 4))))
    (if (call $streq (local.get $s) (global.get $S_C_EXIT)) (then (return (i32.const 5))))
    (i32.const -1))

  ;; parse $n tokens at $t into the a_* globals; 0 for anything argparse would reject
  (func $parse_args (param $t i32) (param $n i32) (result i32)
    (local $i i32) (local $s i32) (local $have i32) (local $id i32)
    (global.set $a_cmd (i32.const 0))
    (global.set $a_desc (global.get $S_EMPTY))
    (global.set $a_tag (global.get $S_EMPTY))
    (global.set $a_date (global.get $S_EMPTY))
    (global.set $a_nf (i32.const 0))
    (global.set $a_inter (i32.const 0))
    (block $fail
      (block $done
        (loop $next
          (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
          (local.set $s (call $tok (local.get $t) (local.get $i)))
          (if (call $is2 (local.get $s) (global.get $S_O_d) (global.get $S_O_desc))
            (then
              (br_if $fail (i32.ge_u (i32.add (local.get $i) (i32.const 1)) (local.get $n)))
              (global.set $a_desc (call $tok (local.get $t) (i32.add (local.get $i) (i32.const 1))))
              (local.set $i (i32.add (local.get $i) (i32.const 2)))
              (br $next)))
          (if (call $is2 (local.get $s) (global.get $S_O_t) (global.get $S_O_tag))
            (then
              (br_if $fail (i32.ge_u (i32.add (local.get $i) (i32.const 1)) (local.get $n)))
              (global.set $a_tag (call $tok (local.get $t) (i32.add (local.get $i) (i32.const 1))))
              (local.set $i (i32.add (local.get $i) (i32.const 2)))
              (br $next)))
          (if (call $is2 (local.get $s) (global.get $S_O_D) (global.get $S_O_date))
            (then
              (br_if $fail (i32.ge_u (i32.add (local.get $i) (i32.const 1)) (local.get $n)))
              (global.set $a_date (call $tok (local.get $t) (i32.add (local.get $i) (i32.const 1))))
              (local.set $i (i32.add (local.get $i) (i32.const 2)))
              (br $next)))
          (if (call $is2 (local.get $s) (global.get $S_O_f) (global.get $S_O_field))
            (then
              (br_if $fail (i32.ge_u (i32.add (local.get $i) (i32.const 2)) (local.get $n)))
              (i32.store (i32.add (global.get $FK) (i32.shl (global.get $a_nf) (i32.const 2)))
                         (call $tok (local.get $t) (i32.add (local.get $i) (i32.const 1))))
              (i32.store (i32.add (global.get $FV) (i32.shl (global.get $a_nf) (i32.const 2)))
                         (call $tok (local.get $t) (i32.add (local.get $i) (i32.const 2))))
              (global.set $a_nf (i32.add (global.get $a_nf) (i32.const 1)))
              (local.set $i (i32.add (local.get $i) (i32.const 3)))
              (br $next)))
          (if (call $is2 (local.get $s) (global.get $S_O_i) (global.get $S_O_inter))
            (then
              (global.set $a_inter (i32.const 1))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $next)))
          (local.set $id (call $cmd_id (local.get $s)))
          (br_if $fail (i32.lt_s (local.get $id) (i32.const 0)))
          (br_if $fail (local.get $have))
          (global.set $a_cmd (local.get $id))
          (local.set $have (i32.const 1))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $next)))
      (return (i32.const 1)))
    (i32.const 0))

  ;; ---------- shlex.split: whitespace, 'single' and "double" quotes ----------
  (func $tput (param $c i32)
    (i32.store8 (global.get $tpos) (local.get $c))
    (global.set $tpos (i32.add (global.get $tpos) (i32.const 1))))

  (func $tok_end
    (call $tput (i32.const 0))
    (i32.store (i32.add (global.get $TOKS) (i32.shl (global.get $ntok) (i32.const 2))) (global.get $tstart))
    (global.set $ntok (i32.add (global.get $ntok) (i32.const 1))))

  (func $shlex (param $p i32) (param $len i32)
    (local $i i32) (local $c i32) (local $q i32) (local $in i32)
    (global.set $ntok (i32.const 0))
    (global.set $tpos (global.get $TOKA))
    (loop $next
      (if (i32.lt_u (local.get $i) (local.get $len))
        (then
          (local.set $c (i32.load8_u (i32.add (local.get $p) (local.get $i))))
          (if (local.get $q)
            (then
              (if (i32.eq (local.get $c) (local.get $q))
                (then (local.set $q (i32.const 0)))
                (else (call $tput (local.get $c)))))
            (else
              (if (i32.or (i32.eq (local.get $c) (i32.const 39)) (i32.eq (local.get $c) (i32.const 34)))
                (then
                  (if (i32.eqz (local.get $in)) (then (global.set $tstart (global.get $tpos))))
                  (local.set $q (local.get $c))
                  (local.set $in (i32.const 1)))
                (else
                  (if (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 9)))
                    (then
                      (if (local.get $in) (then (call $tok_end) (local.set $in (i32.const 0)))))
                    (else
                      (if (i32.eqz (local.get $in)) (then (global.set $tstart (global.get $tpos))))
                      (call $tput (local.get $c))
                      (local.set $in (i32.const 1))))))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $next))))
    (if (local.get $in) (then (call $tok_end))))

  ;; ---------- interactive session: all of stdin is read first, then taken one line per prompt ----------
  (func $is_ws (param $c i32) (result i32)
    (i32.or (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 9)))
            (i32.or (i32.eq (local.get $c) (i32.const 13)) (i32.eq (local.get $c) (i32.const 10)))))

  (func $start_interactive
    (local $len i32) (local $pos i32) (local $ls i32) (local $le i32) (local $n i32)
    (call $putz (global.get $S_M_BANNER))
    (block $eof
      (loop $rd
        (i32.store (i32.const 0) (i32.add (global.get $STDIN) (local.get $len)))
        (i32.store (i32.const 4) (i32.sub (i32.const 65536) (local.get $len)))
        (br_if $eof (call $fd_read (i32.const 0) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (local.set $len (i32.add (local.get $len) (local.get $n)))
        (br $rd)))
    (block $quit
      (loop $prompt
        (call $putz (global.get $S_M_PROMPT))
        (br_if $quit (i32.ge_u (local.get $pos) (local.get $len)))
        (local.set $ls (local.get $pos))
        (loop $find
          (if (i32.and (i32.lt_u (local.get $pos) (local.get $len))
                       (i32.ne (i32.load8_u (i32.add (global.get $STDIN) (local.get $pos))) (i32.const 10)))
            (then (local.set $pos (i32.add (local.get $pos) (i32.const 1))) (br $find))))
        (local.set $le (local.get $pos))
        (if (i32.lt_u (local.get $pos) (local.get $len)) (then (local.set $pos (i32.add (local.get $pos) (i32.const 1)))))
        ;; trim both ends
        (loop $lt
          (if (i32.and (i32.lt_u (local.get $ls) (local.get $le))
                       (call $is_ws (i32.load8_u (i32.add (global.get $STDIN) (local.get $ls)))))
            (then (local.set $ls (i32.add (local.get $ls) (i32.const 1))) (br $lt))))
        (loop $rt
          (if (i32.and (i32.lt_u (local.get $ls) (local.get $le))
                       (call $is_ws (i32.load8_u (i32.add (global.get $STDIN) (i32.sub (local.get $le) (i32.const 1))))))
            (then (local.set $le (i32.sub (local.get $le) (i32.const 1))) (br $rt))))
        (if (i32.eq (local.get $ls) (local.get $le)) (then (br $prompt)))
        (call $shlex (i32.add (global.get $STDIN) (local.get $ls)) (i32.sub (local.get $le) (local.get $ls)))
        (if (call $parse_args (global.get $TOKS) (global.get $ntok))
          (then (br_if $quit (i32.eqz (call $run_logic))))
          (else (call $eputz (global.get $S_M_INVALID))))
        (br $prompt))))

  (func $main (export "_start")
    (local $n i32) (local $argc i32)
    (call $remove_work)
    (drop (call $path_create_directory (i32.const 3) (global.get $S_WORK) (call $strlen (global.get $S_WORK))))
    (local.set $n (call $read_file (global.get $S_SRC) (global.get $DBTEXT) (i32.const 65536)))
    (if (i32.lt_s (local.get $n) (i32.const 0)) (then (local.set $n (i32.const 0))))
    (call $write_file (global.get $S_DB) (global.get $DBTEXT) (local.get $n))
    (drop (call $args_sizes_get (i32.const 384) (i32.const 388)))
    (drop (call $args_get (global.get $ARGV_PTRS) (global.get $ARGV_BUF)))
    (local.set $argc (i32.load (i32.const 384)))
    (if (call $parse_args (i32.add (global.get $ARGV_PTRS) (i32.const 4)) (i32.sub (local.get $argc) (i32.const 1)))
      (then
        (if (global.get $a_inter)
          (then (call $start_interactive))
          (else (drop (call $run_logic))))))
    (call $remove_work)
    (call $flush))
)
