;; Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
;; Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
;; page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html (opened with WASI path_open
;; from the preopened directory fd 3, so run with: wasmtime run --dir . main_wasm.wasm).
;; The markup is matched with plain byte searches ($find/$match), no regex.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec               8..11  byte count result     12..15 opened fd
  ;;   16..63   scratch for int->text
  ;;   1024..   needle / label strings (below)   1200..1224 file name buffer
  ;;   4096..   output buffer (flushed once at the end)
  ;;   16384..  content of the current page
  (global $out (mut i32) (i32.const 4096))
  (global $cs (mut i32) (i32.const 16384))   ;; content start
  (global $ce (mut i32) (i32.const 16384))   ;; content end
  (global $page (mut i32) (i32.const 1))

  (data (i32.const 1024) "<a class=\"yschttl spt\" href=\"")  ;; 29
  (data (i32.const 1056) "\">")                                ;; 2
  (data (i32.const 1060) "</a></h3></div>")                    ;; 15
  (data (i32.const 1080) "</div>")                             ;; 6
  (data (i32.const 1088) "<span class=url>")                   ;; 16
  (data (i32.const 1108) "</span>")                            ;; 7
  (data (i32.const 1120) "&amp;")                              ;; 5
  (data (i32.const 1128) "Page ")                              ;; 5
  (data (i32.const 1136) "Title: ")                            ;; 7
  (data (i32.const 1144) "Summary: ")                          ;; 9
  (data (i32.const 1156) "URL: ")                              ;; 5
  (data (i32.const 1168) "rsc/yahoo_results_p")                ;; 19
  (data (i32.const 1188) ".html")                              ;; 5

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the search object: page number + the content of rsc/yahoo_results_p<page>.html ----
  ;; (the would-be live URL is http://search.yahoo.com/search?p=<query>&b=<(page-1)*10+1>, not used)
  (func $open_page (param $page i32) (result i32)
    (local $i i32) (local $fd i32) (local $n i32)
    (global.set $page (local.get $page))
    ;; file name = "rsc/yahoo_results_p" + digit + ".html" at 1200
    (loop $cp1
      (i32.store8 (i32.add (i32.const 1200) (local.get $i))
        (i32.load8_u (i32.add (i32.const 1168) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $cp1 (i32.lt_u (local.get $i) (i32.const 19))))
    (i32.store8 (i32.const 1219) (i32.add (i32.const 48) (local.get $page)))
    (local.set $i (i32.const 0))
    (loop $cp2
      (i32.store8 (i32.add (i32.const 1220) (local.get $i))
        (i32.load8_u (i32.add (i32.const 1188) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $cp2 (i32.lt_u (local.get $i) (i32.const 5))))
    ;; path_open(dirfd 3, no flags, name, 25, no oflags, rights = fd_read, 0, 0, &fd)
    (if (i32.ne (call $path_open (i32.const 3) (i32.const 0) (i32.const 1200) (i32.const 25)
                  (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 12))
                (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    ;; read up to 16 KiB into 16384
    (i32.store (i32.const 0) (i32.const 16384))
    (i32.store (i32.const 4) (i32.const 16384))
    (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (local.set $n (i32.load (i32.const 8)))
    (drop (call $fd_close (local.get $fd)))
    (global.set $cs (i32.const 16384))
    (global.set $ce (i32.add (i32.const 16384) (local.get $n)))
    (local.get $n))

  ;; ---- byte search ----
  (func $match (param $at i32) (param $needle i32) (param $n i32) (result i32)
    (local $i i32)
    (block $fail
      (loop $next
        (if (i32.ge_u (local.get $i) (local.get $n)) (then (return (i32.const 1))))
        (br_if $fail (i32.ne
          (i32.load8_u (i32.add (local.get $at) (local.get $i)))
          (i32.load8_u (i32.add (local.get $needle) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; first address >= from where needle occurs inside the content, or -1
  (func $find (param $from i32) (param $needle i32) (param $n i32) (result i32)
    (loop $next
      (if (i32.gt_u (i32.add (local.get $from) (local.get $n)) (global.get $ce))
        (then (return (i32.const -1))))
      (if (call $match (local.get $from) (local.get $needle) (local.get $n))
        (then (return (local.get $from))))
      (local.set $from (i32.add (local.get $from) (i32.const 1)))
      (br $next))
    (i32.const -1))

  ;; print content[s,e) with <...> tags stripped and &amp; decoded, like RC's fix()
  (func $put_fixed (param $s i32) (param $e i32)
    (local $c i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $s) (local.get $e)))
        (local.set $c (i32.load8_u (local.get $s)))
        (if (i32.eq (local.get $c) (i32.const 60)) ;; '<'
          (then
            (loop $skip
              (br_if $done (i32.ge_u (local.get $s) (local.get $e)))
              (local.set $c (i32.load8_u (local.get $s)))
              (local.set $s (i32.add (local.get $s) (i32.const 1)))
              (br_if $skip (i32.ne (local.get $c) (i32.const 62))))) ;; '>'
          (else
            (if (i32.and (i32.eq (local.get $c) (i32.const 38)) ;; '&'
                  (call $match (local.get $s) (i32.const 1120) (i32.const 5)))
              (then
                (call $putc (i32.const 38))
                (local.set $s (i32.add (local.get $s) (i32.const 5))))
              (else
                (call $putc (local.get $c))
                (local.set $s (i32.add (local.get $s) (i32.const 1)))))))
        (br $next))))

  ;; ---- print all results of the current page ----
  (func $show (param $page i32)
    (local $pos i32) (local $t i32) (local $b i32) (local $sum i32) (local $c i32) (local $u i32) (local $e i32)
    (drop (call $open_page (local.get $page)))
    (call $put_str (i32.const 1128) (i32.const 5))
    (call $put_int (local.get $page))
    (call $putc (i32.const 10))
    (local.set $pos (global.get $cs))
    (block $done
      (loop $next
        ;; <a class="yschttl spt" href="...">TITLE</a></h3></div>SUMMARY</div> ... <span class=url>URL</span>
        (local.set $t (call $find (local.get $pos) (i32.const 1024) (i32.const 29)))
        (br_if $done (i32.lt_s (local.get $t) (i32.const 0)))
        (local.set $t (call $find (local.get $t) (i32.const 1056) (i32.const 2)))
        (br_if $done (i32.lt_s (local.get $t) (i32.const 0)))
        (local.set $t (i32.add (local.get $t) (i32.const 2)))
        (local.set $b (call $find (local.get $t) (i32.const 1060) (i32.const 15)))
        (br_if $done (i32.lt_s (local.get $b) (i32.const 0)))
        (local.set $sum (i32.add (local.get $b) (i32.const 15)))
        (local.set $c (call $find (local.get $sum) (i32.const 1080) (i32.const 6)))
        (br_if $done (i32.lt_s (local.get $c) (i32.const 0)))
        (local.set $u (call $find (local.get $c) (i32.const 1088) (i32.const 16)))
        (br_if $done (i32.lt_s (local.get $u) (i32.const 0)))
        (local.set $u (i32.add (local.get $u) (i32.const 16)))
        (local.set $e (call $find (local.get $u) (i32.const 1108) (i32.const 7)))
        (br_if $done (i32.lt_s (local.get $e) (i32.const 0)))
        (call $put_str (i32.const 1136) (i32.const 7))
        (call $put_fixed (local.get $t) (local.get $b))
        (call $putc (i32.const 10))
        (call $put_str (i32.const 1144) (i32.const 9))
        (call $put_fixed (local.get $sum) (local.get $c))
        (call $putc (i32.const 10))
        (call $put_str (i32.const 1156) (i32.const 5))
        (call $put_fixed (local.get $u) (local.get $e))
        (call $putc (i32.const 10))
        (call $putc (i32.const 10))
        (local.set $pos (local.get $e))
        (br $next))))

  (func (export "_start")
    (call $show (i32.const 1))
    ;; next page: same search, page + 1
    (call $show (i32.add (global.get $page) (i32.const 1)))
    (call $flush)))
