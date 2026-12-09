;; Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
;; Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
;; No normalization and no percent-decoding. Pointers are absolute addresses; 0 means "absent".
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the 14 test URLs, each NUL-terminated, list ended by an extra NUL
  ;;   3072..   output labels (NUL-terminated, 16 bytes apart)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024)
    "foo://example.com:8042/over/there?name=ferret#nose\00"
    "urn:example:animal:ferret:nose\00"
    "jdbc:mysql://test_user:ouupppssss@localhost:3306/sakila?profileSQL=true\00"
    "ftp://ftp.is.co.za/rfc/rfc1808.txt\00"
    "http://www.ietf.org/rfc/rfc2396.txt#header1\00"
    "ldap://[2001:db8::7]/c=GB?objectClass=one&objectClass=two\00"
    "mailto:John.Doe@example.com\00"
    "news:comp.infosystems.www.servers.unix\00"
    "tel:+1-816-555-1212\00"
    "telnet://192.0.2.16:80/\00"
    "urn:oasis:names:specification:docbook:dtd:xml:4.1.2\00"
    "ssh://alice@example.com\00"
    "https://bob:pass@example.com/place\00"
    "http://example.com/?a=1&b=2+2&c=3&c=4&d=%65%6e%63%6F%64%65%64\00"
    "\00")

  (data (i32.const 3072) "Parsing \00")     ;; 3072
  (data (i32.const 3088) "scheme: \00")     ;; 3088
  (data (i32.const 3104) "username: \00")   ;; 3104
  (data (i32.const 3120) "password: \00")   ;; 3120
  (data (i32.const 3136) "host: \00")       ;; 3136
  (data (i32.const 3152) "port: \00")       ;; 3152
  (data (i32.const 3168) "path: \00")       ;; 3168
  (data (i32.const 3184) "query: \00")      ;; 3184
  (data (i32.const 3200) "fragment: \00")   ;; 3200

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; write the bytes in [s, e)
  (func $put_range (param $s i32) (param $e i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $s) (local.get $e)))
        (call $putc (i32.load8_u (local.get $s)))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $next))))

  ;; address of the NUL that ends the string at p
  (func $strend (param $p i32) (result i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next)))
    (local.get $p))

  ;; "label: " + [s, e) + newline
  (func $field (param $label i32) (param $s i32) (param $e i32)
    (call $put_range (local.get $label) (call $strend (local.get $label)))
    (call $put_range (local.get $s) (local.get $e))
    (call $putc (i32.const 10)))

  ;; ---- searching in [s, e): address of first/last byte c, or 0 ----
  (func $find (param $s i32) (param $e i32) (param $c i32) (result i32)
    (block $nf
      (loop $next
        (br_if $nf (i32.ge_u (local.get $s) (local.get $e)))
        (if (i32.eq (i32.load8_u (local.get $s)) (local.get $c))
          (then (return (local.get $s))))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  (func $rfind (param $s i32) (param $e i32) (param $c i32) (result i32)
    (block $nf
      (loop $next
        (br_if $nf (i32.le_u (local.get $e) (local.get $s)))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (if (i32.eq (i32.load8_u (local.get $e)) (local.get $c))
          (then (return (local.get $e))))
        (br $next)))
    (i32.const 0))

  ;; ---- the parser ----
  (func $parse (param $url i32)
    (local $s i32) (local $e i32) (local $i i32) (local $j i32)
    (local $ss i32) (local $se i32)        ;; scheme
    (local $as i32) (local $ae i32)        ;; authority (has_auth tells if present)
    (local $has_auth i32)
    (local $qs i32) (local $qe i32)        ;; query
    (local $fs i32) (local $fe i32)        ;; fragment
    (local $hs i32) (local $he i32) (local $ps i32)
    (local $at i32) (local $colon i32) (local $rb i32)

    (local.set $s (local.get $url))
    (local.set $e (call $strend (local.get $url)))

    ;; fragment
    (local.set $i (call $find (local.get $s) (local.get $e) (i32.const 35))) ;; '#'
    (if (local.get $i)
      (then
        (local.set $fs (i32.add (local.get $i) (i32.const 1)))
        (local.set $fe (local.get $e))
        (local.set $e (local.get $i))))
    ;; query
    (local.set $i (call $find (local.get $s) (local.get $e) (i32.const 63))) ;; '?'
    (if (local.get $i)
      (then
        (local.set $qs (i32.add (local.get $i) (i32.const 1)))
        (local.set $qe (local.get $e))
        (local.set $e (local.get $i))))
    ;; scheme: text before the first ':' if non-empty and without '/'
    (local.set $i (call $find (local.get $s) (local.get $e) (i32.const 58))) ;; ':'
    (if (local.get $i)
      (then
        (if (i32.and
              (i32.gt_u (local.get $i) (local.get $s))
              (i32.eqz (call $find (local.get $s) (local.get $i) (i32.const 47)))) ;; '/'
          (then
            (local.set $ss (local.get $s))
            (local.set $se (local.get $i))
            (local.set $s (i32.add (local.get $i) (i32.const 1)))))))
    ;; authority: "//" up to the next '/'
    (if (i32.and
          (i32.ge_u (i32.sub (local.get $e) (local.get $s)) (i32.const 2))
          (i32.and
            (i32.eq (i32.load8_u (local.get $s)) (i32.const 47))
            (i32.eq (i32.load8_u (i32.add (local.get $s) (i32.const 1))) (i32.const 47))))
      (then
        (local.set $s (i32.add (local.get $s) (i32.const 2)))
        (local.set $j (call $find (local.get $s) (local.get $e) (i32.const 47)))
        (if (i32.eqz (local.get $j)) (then (local.set $j (local.get $e))))
        (local.set $as (local.get $s))
        (local.set $ae (local.get $j))
        (local.set $has_auth (i32.const 1))
        (local.set $s (local.get $j))))

    ;; ---- print ----
    (call $put_range (i32.const 3072) (call $strend (i32.const 3072)))
    (call $put_range (local.get $url) (call $strend (local.get $url)))
    (call $putc (i32.const 10))
    (if (local.get $ss)
      (then (call $field (i32.const 3088) (local.get $ss) (local.get $se))))
    (if (local.get $has_auth)
      (then
        (local.set $hs (local.get $as))
        ;; userinfo = text before the last '@', split at its first ':'
        (local.set $at (call $rfind (local.get $as) (local.get $ae) (i32.const 64))) ;; '@'
        (if (local.get $at)
          (then
            (local.set $colon (call $find (local.get $as) (local.get $at) (i32.const 58)))
            (if (local.get $colon)
              (then
                (call $field (i32.const 3104) (local.get $as) (local.get $colon))
                (call $field (i32.const 3120) (i32.add (local.get $colon) (i32.const 1)) (local.get $at)))
              (else
                (call $field (i32.const 3104) (local.get $as) (local.get $at))))
            (local.set $hs (i32.add (local.get $at) (i32.const 1)))))
        ;; host[:port]; a ':' inside an IP literal [...] is not a port separator
        (local.set $he (local.get $ae))
        (local.set $colon (call $rfind (local.get $hs) (local.get $ae) (i32.const 58)))
        (if (local.get $colon)
          (then
            (local.set $rb (call $rfind (local.get $hs) (local.get $ae) (i32.const 93))) ;; ']'
            (if (i32.or (i32.eqz (local.get $rb)) (i32.gt_u (local.get $colon) (local.get $rb)))
              (then
                (local.set $he (local.get $colon))
                (local.set $ps (i32.add (local.get $colon) (i32.const 1)))))))
        (if (i32.gt_u (local.get $he) (local.get $hs))
          (then (call $field (i32.const 3136) (local.get $hs) (local.get $he))))
        (if (local.get $ps)
          (then
            (if (i32.gt_u (local.get $ae) (local.get $ps))
              (then (call $field (i32.const 3152) (local.get $ps) (local.get $ae))))))))
    (if (i32.gt_u (local.get $e) (local.get $s))
      (then (call $field (i32.const 3168) (local.get $s) (local.get $e))))
    (if (local.get $qs)
      (then
        (if (i32.gt_u (local.get $qe) (local.get $qs))
          (then (call $field (i32.const 3184) (local.get $qs) (local.get $qe))))))
    (if (local.get $fs)
      (then
        (if (i32.gt_u (local.get $fe) (local.get $fs))
          (then (call $field (i32.const 3200) (local.get $fs) (local.get $fe))))))
    (call $putc (i32.const 10)))

  (func (export "_start") (local $p i32)
    (local.set $p (i32.const 1024))
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $parse (local.get $p))
        (local.set $p (i32.add (call $strend (local.get $p)) (i32.const 1)))
        (br $next)))
    (call $flush)))
