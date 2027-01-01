;; Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Changed (D102): the run times go to stderr, as in the other languages.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))

  (memory (export "memory") 4)

  ;; Memory layout:
  ;;   0..7      iovec for fd_write        8..11     bytes written
  ;;   16..23    clock_time_get result
  ;;   256..1227 text constants (below)    4096..    output buffer (flushed after each algorithm and at the end)
  ;;   32768     all permutations of A..: 8-byte records, the first n bytes used
  ;;   80000     the superpermutation under construction (40000 bytes)
  ;;   120000    one flag byte per permutation (to find / taken)
  ;;   126000    trial permutations (up to 720 records)
  ;;   132000    used[] flags, 132016 cur[] chars, 132032 buf[], 133000 weights (5 x f64), 133100 order (5 x i32)
  ;;   133200    run times in seconds (5 x f64)
  (global $ALL i32 (i32.const 32768))
  (global $SP i32 (i32.const 80000))
  (global $FLAGS i32 (i32.const 120000))
  (global $TRIALS i32 (i32.const 126000))
  (global $USED i32 (i32.const 132000))
  (global $CUR i32 (i32.const 132016))
  (global $BUF i32 (i32.const 132032))
  (global $WEIGHTS i32 (i32.const 133000))
  (global $ORDER i32 (i32.const 133100))
  (global $RUNTIMES i32 (i32.const 133200))

  (global $out (mut i32) (i32.const 4096))
  (global $n (mut i32) (i32.const 0))        ;; characters in use
  (global $nperms (mut i32) (i32.const 0))   ;; n!
  (global $splen (mut i32) (i32.const 0))    ;; length of the superpermutation
  (global $pcnt (mut i32) (i32.const 0))     ;; permutations written by $permute

  (data (i32.const 256) "Generate a short Superpermutation of n characters A... as a string using various algorithms.\0a")
  (data (i32.const 349) "\0a###\0a### ")
  (data (i32.const 358) "\0a###\0a\0a")
  (data (i32.const 364) "\0a\0a")
  (data (i32.const 366) "  For N=")
  (data (i32.const 374) ": SP length ")
  (data (i32.const 386) " Max: ")
  (data (i32.const 392) " Weight: ")
  (data (i32.const 401) "                              Overall Weight: ")
  (data (i32.const 447) "\0a###\0a### Algorithms ordered by shortest superpermutations first\0a###\0a")
  (data (i32.const 515) " (")
  (data (i32.const 517) ")\0a")
  (data (i32.const 519) "ABCDEFGHIJKLMNOPQRSTUVWXYZ")
  (data (i32.const 545) "s_perm0")
  (data (i32.const 552) "s_perm1")
  (data (i32.const 559) "s_perm2")
  (data (i32.const 566) "s_perm3_max")
  (data (i32.const 577) "s_perm3_min")
  (data (i32.const 588) "Uses greedy algorithm of adding another char (or two, or three, ...)\0auntil an unseen perm is formed in the last n chars")
  (data (i32.const 707) "Uses algorithm of concatenating all perms in order if not already part\0aof concatenation.")
  (data (i32.const 795) "Uses algorithm of concatenating all perms in order first-last-nextfirst-\0anextlast... if not already part of concatenation.")
  (data (i32.const 917) "Uses algorithm of concatenating all perms in order first,\0anext_with_MOST_chars_in_same_position_as_last_n_chars, ...")
  (data (i32.const 1033) "Uses algorithm of concatenating all perms in order first,\0anext_with_LEAST_chars_in_same_position_as_last_n_chars, ...")
  (data (i32.const 1160) " seconds\0a")
  (data (i32.const 1170) "\0a###\0a### Algorithms ordered by shortest runtime first\0a###\0a")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32)
    (memory.copy (global.get $out) (local.get $p) (local.get $len))
    (global.set $out (i32.add (global.get $out) (local.get $len))))

  (func $put_pad (param $k i32)   ;; k spaces
    (block $done
      (loop $l
        (br_if $done (i32.le_s (local.get $k) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))
        (br $l))))

  (func $ndigits (param $v i64) (result i32)
    (local $c i32)
    (local.set $c (i32.const 1))
    (block $d
      (loop $l
        (br_if $d (i64.lt_u (local.get $v) (i64.const 10)))
        (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br $l)))
    (local.get $c))

  ;; v written with exactly w digits (leading zeros)
  (func $put_digits (param $v i64) (param $w i32)
    (local $i i32)
    (local.set $i (local.get $w))
    (block $d
      (loop $l
        (br_if $d (i32.le_s (local.get $i) (i32.const 0)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (i32.store8 (i32.add (global.get $out) (local.get $i))
          (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
        (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
        (br $l)))
    (global.set $out (i32.add (global.get $out) (local.get $w))))

  (func $put_u (param $v i64)
    (call $put_digits (local.get $v) (call $ndigits (local.get $v))))

  (func $put_u_pad (param $v i64) (param $width i32)
    (call $put_pad (i32.sub (local.get $width) (call $ndigits (local.get $v))))
    (call $put_u (local.get $v)))

  ;; x with d decimals, right-aligned in width (like %5.2f); rounds half to even on x * 10^d
  (func $put_fixed (param $x f64) (param $d i32) (param $width i32)
    (local $scale i64) (local $scaled i64) (local $ip i64) (local $k i32)
    (local.set $scale (i64.const 1))
    (block $done
      (loop $l
        (br_if $done (i32.ge_s (local.get $k) (local.get $d)))
        (local.set $scale (i64.mul (local.get $scale) (i64.const 10)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $l)))
    (local.set $scaled
      (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.convert_i64_s (local.get $scale))))))
    (local.set $ip (i64.div_u (local.get $scaled) (local.get $scale)))
    (call $put_pad
      (i32.sub (i32.sub (local.get $width) (call $ndigits (local.get $ip)))
               (i32.add (i32.const 1) (local.get $d))))
    (call $put_u (local.get $ip))
    (call $putc (i32.const 46))
    (call $put_digits (i64.rem_u (local.get $scaled) (local.get $scale)) (local.get $d)))

  (func $flush (param $fd i32)   ;; 1 = stdout, 2 = stderr
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; the monotonic clock (id 1) in nanoseconds
  (func $now (result i64)
    (drop (call $clock_time_get (i32.const 1) (i64.const 1) (i32.const 16)))
    (i64.load (i32.const 16)))

  ;; ---- permutations ----

  ;; All arrangements of the k bytes at s by position, in lexicographic index order (like
  ;; itertools.permutations), written as 8-byte records at out; $pcnt counts them.
  (func $permute (param $s i32) (param $k i32) (param $depth i32) (param $out i32)
    (local $i i32)
    (if (i32.eq (local.get $depth) (local.get $k))
      (then
        (i64.store (i32.add (local.get $out) (i32.shl (global.get $pcnt) (i32.const 3))) (i64.const 0))
        (memory.copy (i32.add (local.get $out) (i32.shl (global.get $pcnt) (i32.const 3)))
                     (global.get $CUR) (local.get $k))
        (global.set $pcnt (i32.add (global.get $pcnt) (i32.const 1)))
        (return)))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $k)))
        (if (i32.eqz (i32.load8_u (i32.add (global.get $USED) (local.get $i))))
          (then
            (i32.store8 (i32.add (global.get $USED) (local.get $i)) (i32.const 1))
            (i32.store8 (i32.add (global.get $CUR) (local.get $depth))
                        (i32.load8_u (i32.add (local.get $s) (local.get $i))))
            (call $permute (local.get $s) (local.get $k) (i32.add (local.get $depth) (i32.const 1)) (local.get $out))
            (i32.store8 (i32.add (global.get $USED) (local.get $i)) (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l))))

  (func $gen_perms (param $s i32) (param $k i32) (param $out i32) (result i32)
    (global.set $pcnt (i32.const 0))
    (i64.store (global.get $USED) (i64.const 0))
    (call $permute (local.get $s) (local.get $k) (i32.const 0) (local.get $out))
    (global.get $pcnt))

  (func $setup (param $n i32)
    (global.set $n (local.get $n))
    (global.set $nperms (call $gen_perms (i32.const 519) (local.get $n) (global.get $ALL)))
    (global.set $splen (i32.const 0)))

  (func $perm (param $i i32) (result i32)
    (i32.add (global.get $ALL) (i32.shl (local.get $i) (i32.const 3))))

  ;; compare n bytes: -1, 0 or 1
  (func $cmp_n (param $a i32) (param $b i32) (result i32)
    (local $j i32) (local $ca i32) (local $cb i32)
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $j) (global.get $n)))
        (local.set $ca (i32.load8_u (i32.add (local.get $a) (local.get $j))))
        (local.set $cb (i32.load8_u (i32.add (local.get $b) (local.get $j))))
        (if (i32.lt_u (local.get $ca) (local.get $cb)) (then (return (i32.const -1))))
        (if (i32.gt_u (local.get $ca) (local.get $cb)) (then (return (i32.const 1))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $l)))
    (i32.const 0))

  ;; index of the n bytes at p among the (sorted) permutations, or -1
  (func $find_perm (param $p i32) (result i32)
    (local $lo i32) (local $hi i32) (local $mid i32) (local $c i32)
    (local.set $hi (i32.sub (global.get $nperms) (i32.const 1)))
    (block $done
      (loop $l
        (br_if $done (i32.gt_s (local.get $lo) (local.get $hi)))
        (local.set $mid (i32.shr_u (i32.add (local.get $lo) (local.get $hi)) (i32.const 1)))
        (local.set $c (call $cmp_n (local.get $p) (call $perm (local.get $mid))))
        (if (i32.eqz (local.get $c)) (then (return (local.get $mid))))
        (if (i32.lt_s (local.get $c) (i32.const 0))
          (then (local.set $hi (i32.sub (local.get $mid) (i32.const 1))))
          (else (local.set $lo (i32.add (local.get $mid) (i32.const 1)))))
        (br $l)))
    (i32.const -1))

  ;; append len bytes to the superpermutation
  (func $sp_append (param $p i32) (param $len i32)
    (memory.copy (i32.add (global.get $SP) (global.get $splen)) (local.get $p) (local.get $len))
    (global.set $splen (i32.add (global.get $splen) (local.get $len))))

  ;; does the superpermutation contain the n bytes at p?
  (func $sp_has (param $p i32) (result i32)
    (local $i i32) (local $last i32) (local $j i32)
    (local.set $last (i32.sub (global.get $splen) (global.get $n)))
    (block $notfound
      (loop $outer
        (br_if $notfound (i32.gt_s (local.get $i) (local.get $last)))
        (local.set $j (i32.const 0))
        (block $mismatch
          (loop $inner
            (br_if $mismatch
              (i32.ne (i32.load8_u (i32.add (i32.add (global.get $SP) (local.get $i)) (local.get $j)))
                      (i32.load8_u (i32.add (local.get $p) (local.get $j)))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (if (i32.eq (local.get $j) (global.get $n)) (then (return (i32.const 1))))
            (br $inner)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer)))
    (i32.const 0))

  ;; trap unless every permutation is in the superpermutation
  (func $check
    (local $i i32)
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (global.get $nperms)))
        (if (i32.eqz (call $sp_has (call $perm (local.get $i)))) (then (unreachable)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l))))

  ;; ---- the five algorithms: each leaves its result in the superpermutation buffer ----

  ;; Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
  (func $s_perm0 (param $n i32)
    (local $left i32) (local $done i32) (local $skip i32) (local $len i32) (local $nt i32)
    (local $t i32) (local $idx i32)
    (call $setup (local.get $n))
    (memory.fill (global.get $FLAGS) (i32.const 1) (global.get $nperms))
    (i32.store8 (global.get $FLAGS) (i32.const 0))
    (local.set $left (i32.sub (global.get $nperms) (i32.const 1)))
    (call $sp_append (call $perm (i32.const 0)) (local.get $n))
    (block $all
      (loop $step
        (br_if $all (i32.le_s (local.get $left) (i32.const 0)))
        (local.set $done (i32.const 0))
        (local.set $skip (i32.const 1))
        (block $skips
          (loop $sk
            (br_if $skips (i32.ge_u (local.get $skip) (local.get $n)))
            (br_if $skips (local.get $done))
            (local.set $len (global.get $splen))
            (local.set $nt
              (call $gen_perms
                (i32.add (global.get $SP) (i32.sub (local.get $len) (local.get $n)))
                (local.get $skip) (global.get $TRIALS)))
            (local.set $t (i32.const 0))
            (block $trials
              (loop $tr
                (br_if $trials (i32.ge_u (local.get $t) (local.get $nt)))
                ;; buf = last (n - skip) chars of sp, then the trial
                (memory.copy (global.get $BUF)
                  (i32.add (global.get $SP) (i32.sub (local.get $len) (i32.sub (local.get $n) (local.get $skip))))
                  (i32.sub (local.get $n) (local.get $skip)))
                (memory.copy (i32.add (global.get $BUF) (i32.sub (local.get $n) (local.get $skip)))
                  (i32.add (global.get $TRIALS) (i32.shl (local.get $t) (i32.const 3)))
                  (local.get $skip))
                (local.set $idx (call $find_perm (global.get $BUF)))
                (if (i32.ge_s (local.get $idx) (i32.const 0))
                  (then
                    (if (i32.load8_u (i32.add (global.get $FLAGS) (local.get $idx)))
                      (then
                        (call $sp_append
                          (i32.add (global.get $TRIALS) (i32.shl (local.get $t) (i32.const 3)))
                          (local.get $skip))
                        (i32.store8 (i32.add (global.get $FLAGS) (local.get $idx)) (i32.const 0))
                        (local.set $left (i32.sub (local.get $left) (i32.const 1)))
                        (local.set $done (i32.const 1))
                        (br $trials)))))
                (local.set $t (i32.add (local.get $t) (i32.const 1)))
                (br $tr)))
            (local.set $skip (i32.add (local.get $skip) (i32.const 1)))
            (br $sk)))
        (if (i32.eqz (local.get $done)) (then (unreachable)))
        (br $step)))
    (call $check))

  ;; Concatenate all perms, last to first, if not already part of the concatenation.
  (func $s_perm1 (param $n i32)
    (local $i i32)
    (call $setup (local.get $n))
    (local.set $i (global.get $nperms))
    (block $done
      (loop $l
        (br_if $done (i32.eqz (local.get $i)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (if (i32.eqz (call $sp_has (call $perm (local.get $i))))
          (then (call $sp_append (call $perm (local.get $i)) (local.get $n))))
        (br $l)))
    (call $check))

  ;; Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
  (func $s_perm2 (param $n i32)
    (local $lo i32) (local $hi i32)
    (call $setup (local.get $n))
    (local.set $hi (global.get $nperms))   ;; perms[lo, hi) remain
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $lo) (local.get $hi)))
        (if (i32.eqz (call $sp_has (call $perm (local.get $lo))))
          (then (call $sp_append (call $perm (local.get $lo)) (local.get $n))))
        (local.set $lo (i32.add (local.get $lo) (i32.const 1)))
        (if (i32.lt_u (local.get $lo) (local.get $hi))
          (then
            (local.set $hi (i32.sub (local.get $hi) (i32.const 1)))
            (if (i32.eqz (call $sp_has (call $perm (local.get $hi))))
              (then (call $sp_append (call $perm (local.get $hi)) (local.get $n))))))
        (br $l)))
    (call $check))

  ;; First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the
  ;; last n chars.
  (func $s_perm3 (param $n i32) (param $sign i32)
    (local $left i32) (local $len i32) (local $lastn i32) (local $m i32) (local $best i32)
    (local $best_val i32) (local $i i32) (local $j i32) (local $score i32) (local $v i32) (local $p i32)
    (call $setup (local.get $n))
    (memory.fill (global.get $FLAGS) (i32.const 0) (global.get $nperms))
    (local.set $left (global.get $nperms))
    (block $all
      (loop $step
        (br_if $all (i32.le_s (local.get $left) (i32.const 0)))
        (local.set $len (global.get $splen))
        (if (i32.lt_u (local.get $len) (local.get $n))
          (then (local.set $lastn (global.get $SP)) (local.set $m (local.get $len)))
          (else
            (local.set $lastn (i32.add (global.get $SP) (i32.sub (local.get $len) (local.get $n))))
            (local.set $m (local.get $n))))
        (local.set $best (i32.const -1))
        (local.set $best_val (i32.const -1000000))
        (local.set $i (i32.const 0))
        (block $scan
          (loop $sc
            (br_if $scan (i32.ge_u (local.get $i) (global.get $nperms)))
            (if (i32.eqz (i32.load8_u (i32.add (global.get $FLAGS) (local.get $i))))
              (then
                (local.set $p (call $perm (local.get $i)))
                (local.set $score (i32.const 0))
                (local.set $j (i32.const 0))
                (block $cnt
                  (loop $cl
                    (br_if $cnt (i32.ge_u (local.get $j) (local.get $m)))
                    (if (i32.eq (i32.load8_u (i32.add (local.get $p) (local.get $j)))
                                (i32.load8_u (i32.add (local.get $lastn) (local.get $j))))
                      (then (local.set $score (i32.add (local.get $score) (i32.const 1)))))
                    (local.set $j (i32.add (local.get $j) (i32.const 1)))
                    (br $cl)))
                (local.set $v (i32.mul (local.get $sign) (local.get $score)))
                (if (i32.gt_s (local.get $v) (local.get $best_val))
                  (then
                    (local.set $best_val (local.get $v))
                    (local.set $best (local.get $i))))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $sc)))
        (i32.store8 (i32.add (global.get $FLAGS) (local.get $best)) (i32.const 1))
        (if (i32.eqz (call $sp_has (call $perm (local.get $best))))
          (then (call $sp_append (call $perm (local.get $best)) (local.get $n))))
        (local.set $left (i32.sub (local.get $left) (i32.const 1)))
        (br $step)))
    (call $check))

  (func $run_algo (param $a i32) (param $n i32)
    (if (i32.eq (local.get $a) (i32.const 0)) (then (call $s_perm0 (local.get $n)) (return)))
    (if (i32.eq (local.get $a) (i32.const 1)) (then (call $s_perm1 (local.get $n)) (return)))
    (if (i32.eq (local.get $a) (i32.const 2)) (then (call $s_perm2 (local.get $n)) (return)))
    (if (i32.eq (local.get $a) (i32.const 3)) (then (call $s_perm3 (local.get $n) (i32.const 1)) (return)))
    (call $s_perm3 (local.get $n) (i32.const -1)))

  (func $put_name (param $a i32)
    (if (i32.eq (local.get $a) (i32.const 0)) (then (call $put_str (i32.const 545) (i32.const 7)) (return)))
    (if (i32.eq (local.get $a) (i32.const 1)) (then (call $put_str (i32.const 552) (i32.const 7)) (return)))
    (if (i32.eq (local.get $a) (i32.const 2)) (then (call $put_str (i32.const 559) (i32.const 7)) (return)))
    (if (i32.eq (local.get $a) (i32.const 3)) (then (call $put_str (i32.const 566) (i32.const 11)) (return)))
    (call $put_str (i32.const 577) (i32.const 11)))

  (func $name_len (param $a i32) (result i32)
    (select (i32.const 7) (i32.const 11) (i32.lt_u (local.get $a) (i32.const 3))))

  (func $put_doc (param $a i32)
    (if (i32.eq (local.get $a) (i32.const 0)) (then (call $put_str (i32.const 588) (i32.const 119)) (return)))
    (if (i32.eq (local.get $a) (i32.const 1)) (then (call $put_str (i32.const 707) (i32.const 88)) (return)))
    (if (i32.eq (local.get $a) (i32.const 2)) (then (call $put_str (i32.const 795) (i32.const 122)) (return)))
    (if (i32.eq (local.get $a) (i32.const 3)) (then (call $put_str (i32.const 917) (i32.const 116)) (return)))
    (call $put_str (i32.const 1033) (i32.const 117)))

  ;; n! * n
  (func $longest (param $n i32) (result i64)
    (local $f i64) (local $k i32)
    (local.set $f (i64.const 1))
    (local.set $k (i32.const 1))
    (block $done
      (loop $l
        (br_if $done (i32.gt_u (local.get $k) (local.get $n)))
        (local.set $f (i64.mul (local.get $f) (i64.extend_i32_u (local.get $k))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $l)))
    (i64.mul (local.get $f) (i64.extend_i32_u (local.get $n))))

  ;; 7th root of x (0 <= x <= 1) by bisection: WebAssembly has no pow
  (func $root7 (param $x f64) (result f64)
    (local $lo f64) (local $hi f64) (local $mid f64) (local $p f64) (local $it i32) (local $k i32)
    (local.set $hi (f64.const 1))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $it) (i32.const 200)))
        (local.set $mid (f64.div (f64.add (local.get $lo) (local.get $hi)) (f64.const 2)))
        (local.set $p (f64.const 1))
        (local.set $k (i32.const 0))
        (block $pd
          (loop $pl
            (br_if $pd (i32.ge_u (local.get $k) (i32.const 7)))
            (local.set $p (f64.mul (local.get $p) (local.get $mid)))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $pl)))
        (if (f64.lt (local.get $p) (local.get $x))
          (then (local.set $lo (local.get $mid)))
          (else (local.set $hi (local.get $mid))))
        (local.set $it (i32.add (local.get $it) (i32.const 1)))
        (br $l)))
    (f64.div (f64.add (local.get $lo) (local.get $hi)) (f64.const 2)))

  ;; The algorithms with their value in vals, one per line: the largest first if sign is 1, the smallest first if it is -1.
  (func $put_ranking (param $vals i32) (param $sign f64)
    (local $a i32) (local $i i32) (local $j i32) (local $t i32)
    ;; order = the indexes, sorted (stable insertion sort)
    (local.set $i (i32.const 0))
    (block $init
      (loop $il
        (br_if $init (i32.ge_u (local.get $i) (i32.const 5)))
        (i32.store (i32.add (global.get $ORDER) (i32.shl (local.get $i) (i32.const 2))) (local.get $i))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $il)))
    (local.set $i (i32.const 1))
    (block $sorted
      (loop $so
        (br_if $sorted (i32.ge_u (local.get $i) (i32.const 5)))
        (local.set $j (local.get $i))
        (block $ins
          (loop $in
            (br_if $ins (i32.eqz (local.get $j)))
            (br_if $ins
              (i32.eqz (f64.gt
                (f64.mul (local.get $sign) (f64.load (i32.add (local.get $vals)
                  (i32.shl (i32.load (i32.add (global.get $ORDER) (i32.shl (local.get $j) (i32.const 2)))) (i32.const 3)))))
                (f64.mul (local.get $sign) (f64.load (i32.add (local.get $vals)
                  (i32.shl (i32.load (i32.add (global.get $ORDER) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 2)))) (i32.const 3))))))))
            (local.set $t (i32.load (i32.add (global.get $ORDER) (i32.shl (local.get $j) (i32.const 2)))))
            (i32.store (i32.add (global.get $ORDER) (i32.shl (local.get $j) (i32.const 2)))
              (i32.load (i32.add (global.get $ORDER) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 2)))))
            (i32.store (i32.add (global.get $ORDER) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 2)))
              (local.get $t))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $in)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $so)))
    (local.set $i (i32.const 0))
    (block $pr
      (loop $pl
        (br_if $pr (i32.ge_u (local.get $i) (i32.const 5)))
        (local.set $a (i32.load (i32.add (global.get $ORDER) (i32.shl (local.get $i) (i32.const 2)))))
        (call $put_pad (i32.sub (i32.const 12) (call $name_len (local.get $a))))
        (call $put_name (local.get $a))
        (call $put_str (i32.const 515) (i32.const 2))
        (call $put_fixed (f64.load (i32.add (local.get $vals) (i32.shl (local.get $a) (i32.const 3)))) (i32.const 3) (i32.const 0))
        (call $put_str (i32.const 517) (i32.const 2))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $pl))))

  (func $main (export "_start")
    (local $a i32) (local $n i32) (local $len i64) (local $mx i64) (local $r f64) (local $wt f64)
    (local $weight f64) (local $start i64) (local $runtime f64)
    (call $put_str (i32.const 256) (i32.const 93))
    (block $algos
      (loop $al
        (br_if $algos (i32.ge_u (local.get $a) (i32.const 5)))
        (call $put_str (i32.const 349) (i32.const 9))
        (call $put_name (local.get $a))
        (call $put_str (i32.const 358) (i32.const 6))
        (call $put_doc (local.get $a))
        (call $put_str (i32.const 364) (i32.const 2))
        (local.set $weight (f64.const 1))
        (local.set $runtime (f64.const 0))
        (local.set $n (i32.const 1))
        (block $ns
          (loop $nl
            (br_if $ns (i32.gt_u (local.get $n) (i32.const 7)))
            (local.set $start (call $now))
            (call $run_algo (local.get $a) (local.get $n))
            (local.set $runtime (f64.add (local.get $runtime)
              (f64.div (f64.convert_i64_s (i64.sub (call $now) (local.get $start))) (f64.const 1e9))))
            (local.set $len (i64.extend_i32_u (global.get $splen)))
            (local.set $mx (call $longest (local.get $n)))
            (local.set $r (f64.div (f64.convert_i64_s (local.get $len)) (f64.convert_i64_s (local.get $mx))))
            (local.set $wt (f64.mul (local.get $r) (local.get $r)))
            (call $put_str (i32.const 366) (i32.const 8))
            (call $put_u (i64.extend_i32_u (local.get $n)))
            (call $put_str (i32.const 374) (i32.const 12))
            (call $put_u_pad (local.get $len) (i32.const 5))
            (call $put_str (i32.const 386) (i32.const 6))
            (call $put_u_pad (local.get $mx) (i32.const 5))
            (call $put_str (i32.const 392) (i32.const 9))
            (call $put_fixed (local.get $wt) (i32.const 2) (i32.const 5))
            (call $putc (i32.const 10))
            (local.set $weight (f64.mul (local.get $weight) (local.get $wt)))
            (local.set $n (i32.add (local.get $n) (i32.const 1)))
            (br $nl)))
        (local.set $weight (f64.div (f64.const 1) (call $root7 (local.get $weight))))
        (call $put_str (i32.const 401) (i32.const 46))
        (call $put_fixed (local.get $weight) (i32.const 2) (i32.const 5))
        (call $putc (i32.const 10))
        (f64.store (i32.add (global.get $WEIGHTS) (i32.shl (local.get $a) (i32.const 3))) (local.get $weight))
        (f64.store (i32.add (global.get $RUNTIMES) (i32.shl (local.get $a) (i32.const 3))) (local.get $runtime))
        (call $flush (i32.const 1))
        ;; the run time, to stderr
        (call $put_pad (i32.const 2))
        (call $put_name (local.get $a))
        (call $putc (i32.const 58))
        (call $putc (i32.const 32))
        (call $put_fixed (local.get $runtime) (i32.const 1) (i32.const 0))
        (call $put_str (i32.const 1160) (i32.const 9))
        (call $flush (i32.const 2))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (br $al)))

    (call $put_str (i32.const 447) (i32.const 68))
    (call $put_ranking (global.get $WEIGHTS) (f64.const 1))
    (call $flush (i32.const 1))
    (call $put_str (i32.const 1170) (i32.const 58))
    (call $put_ranking (global.get $RUNTIMES) (f64.const -1))
    (call $flush (i32.const 2)))
)
