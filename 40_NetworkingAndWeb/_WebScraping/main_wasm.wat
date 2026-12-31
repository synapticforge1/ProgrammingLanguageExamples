;; Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
;; Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WASI preview 1 has no network access, so this program only reads the saved page rsc/utc_page.html (preopened directory ".",
;; run with: wasmtime run --dir . main.wasm) and extracts the time from the id=ct span and the date from the id=ctdat span.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec   8..11 count result   12..15 opened fd
  ;;   256 "id=ct " (6)   272 "id=ctdat" (8)   288 "rsc/utc_page.html" (17)   320 " UTC\n" (5)
  ;;   4096..8191 output buffer   8192..  page text (up to 16000 bytes)
  (data (i32.const 256) "id=ct ")
  (data (i32.const 272) "id=ctdat")
  (data (i32.const 288) "rsc/utc_page.html")
  (data (i32.const 320) " UTC\n")
  (global $out (mut i32) (i32.const 4096))
  (global $page i32 (i32.const 8192))
  (global $plen (mut i32) (i32.const 0))
  (global $es (mut i32) (i32.const 0))   ;; start of extracted text
  (global $ee (mut i32) (i32.const 0))   ;; end of extracted text

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; index of needle in page, or -1
  (func $find (param $np i32) (param $nl i32) (result i32)
    (local $i i32) (local $j i32)
    (block $notfound
      (loop $outer
        (br_if $notfound (i32.gt_s (i32.add (local.get $i) (local.get $nl)) (global.get $plen)))
        (local.set $j (i32.const 0))
        (block $mismatch
          (loop $cmp
            (br_if $mismatch
              (i32.ne (i32.load8_u (i32.add (global.get $page) (i32.add (local.get $i) (local.get $j))))
                      (i32.load8_u (i32.add (local.get $np) (local.get $j)))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br_if $cmp (i32.lt_s (local.get $j) (local.get $nl)))
            (return (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer)))
    (i32.const -1))

  ;; locate the text of the element whose tag starts with the needle: sets $es/$ee, returns 1 if found
  (func $element (param $np i32) (param $nl i32) (result i32)
    (local $i i32)
    (local.set $i (call $find (local.get $np) (local.get $nl)))
    (if (i32.lt_s (local.get $i) (i32.const 0)) (then (return (i32.const 0))))
    ;; advance to the '>' closing the tag
    (block $got_gt
      (loop $gt
        (br_if $got_gt (i32.ge_s (local.get $i) (global.get $plen)))
        (br_if $got_gt (i32.eq (i32.load8_u (i32.add (global.get $page) (local.get $i))) (i32.const 62)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $gt)))
    (local.set $i (i32.add (local.get $i) (i32.const 1)))
    (global.set $es (i32.add (global.get $page) (local.get $i)))
    ;; advance to the next '<'
    (block $got_lt
      (loop $lt
        (br_if $got_lt (i32.ge_s (local.get $i) (global.get $plen)))
        (br_if $got_lt (i32.eq (i32.load8_u (i32.add (global.get $page) (local.get $i))) (i32.const 60)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $lt)))
    (global.set $ee (i32.add (global.get $page) (local.get $i)))
    (i32.const 1))

  (func $main (export "_start")
    (local $ts i32) (local $te i32)
    ;; open rsc/utc_page.html relative to preopened fd 3, then read it
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 288) (i32.const 17) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (i32.store (i32.const 0) (global.get $page))
    (i32.store (i32.const 4) (i32.const 16000))
    (drop (call $fd_read (i32.load (i32.const 12)) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $plen (i32.load (i32.const 8)))

    ;; time span
    (if (i32.eqz (call $element (i32.const 256) (i32.const 6))) (then (unreachable)))
    (local.set $ts (global.get $es))
    (local.set $te (global.get $ee))
    ;; date span, printed first
    (if (i32.eqz (call $element (i32.const 272) (i32.const 8))) (then (unreachable)))
    (call $put_str (global.get $es) (i32.sub (global.get $ee) (global.get $es)))
    (call $putc (i32.const 32))
    (call $put_str (local.get $ts) (i32.sub (local.get $te) (local.get $ts)))
    (call $put_str (i32.const 320) (i32.const 5))
    (call $flush))
)
