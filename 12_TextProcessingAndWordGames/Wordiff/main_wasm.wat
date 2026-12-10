;; Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/words.txt through path_open on the preopened directory
;; (fd 3), so run it with the folder preopened: wasmtime run --dir . main_wasm.wat
;; Interactive game, run with a fixed script so the output is the same every time: the players' line and the
;; moves come from the scripted input table instead of the keyboard, and the start word is fixed.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))

  (memory (export "memory") 260)
  ;; Memory layout:
  ;;   0..7 iovec   8..11 result   12..15 opened fd
  ;;   0x1000   output buffer (flushed once at the end)
  ;;   0x4000   the words played so far (i32 pointers)      0x4200  alternative words found (i32 pointers)
  ;;   0x8400   the word being checked (length byte, letters)   0x8800  26 letter counts (i32)
  ;;   0x9000   player name pointers   0x9100  player names   0x9500  copies of the words played
  ;;   0xC000   text pieces and the scripted input (every string is a length byte followed by its letters)
  ;;   0x10000  the file rsc/words.txt (up to 5 MB)
  ;;   0x520000 the dictionary words (length byte, lower-case letters)
  ;;   0xA20000 hash table of the dictionary (1M i32 slots)   0xE20000  the dictionary words in file order (i32 pointers)

  (global $out (mut i32) (i32.const 4096))
  (global $store (mut i32) (i32.const 0x520000))
  (global $nwords (mut i32) (i32.const 0))
  (global $hist_n (mut i32) (i32.const 0))
  (global $hs (mut i32) (i32.const 0x9500))
  (global $script (mut i32) (i32.const 0))
  (global $S_HDR1 i32 (i32.const 49152))
  (data (i32.const 49152) "\1b--- WELCOME TO WORDIFF ---\0a")
  (global $S_HDR2 i32 (i32.const 49180))
  (data (i32.const 49180) "\4dHOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.\0a")
  (global $S_HDR3 i32 (i32.const 49258))
  (data (i32.const 49258) "\24Example: CAT -> COAT -> BOAT -> BOT\0a")
  (global $S_HDR4 i32 (i32.const 49295))
  (data (i32.const 49295) "\1b--------------------------\0a")
  (global $S_INIT i32 (i32.const 49323))
  (data (i32.const 49323) "\1bInitializing dictionary...\0a")
  (global $S_NODIC i32 (i32.const 49351))
  (data (i32.const 49351) "\46Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.\0a")
  (global $S_PROMPT i32 (i32.const 49422))
  (data (i32.const 49422) "\45Space separated list of contestants (leave empty for single player): ")
  (global $S_START i32 (i32.const 49492))
  (data (i32.const 49492) "\10\0aStarting word: ")
  (global $S_M1 i32 (i32.const 49509))
  (data (i32.const 49509) "\22That word is not in my dictionary\0a")
  (global $S_M2 i32 (i32.const 49544))
  (data (i32.const 49544) "\1cThat word was already used.\0a")
  (global $S_M3 i32 (i32.const 49573))
  (data (i32.const 49573) "\2eWord is not derived by removal of one letter.\0a")
  (global $S_M4 i32 (i32.const 49620))
  (data (i32.const 49620) "\2eMore than one character insertion difference.\0a")
  (global $S_M5 i32 (i32.const 49667))
  (data (i32.const 49667) "\30Word is not derived by insertion of one letter.\0a")
  (global $S_M6 i32 (i32.const 49716))
  (data (i32.const 49716) "\31More or less than exactly one character changed.\0a")
  (global $S_OVER1 i32 (i32.const 49766))
  (data (i32.const 49766) "\0b\0aGAME OVER ")
  (global $S_OVER2 i32 (i32.const 49778))
  (data (i32.const 49778) "\02!\0a")
  (global $S_USED i32 (i32.const 49781))
  (data (i32.const 49781) "\15You could have used: ")
  (global $S_COMMA i32 (i32.const 49803))
  (data (i32.const 49803) "\02, ")
  (global $S_PAR1 i32 (i32.const 49806))
  (data (i32.const 49806) "\02 (")
  (global $S_PAR2 i32 (i32.const 49809))
  (data (i32.const 49809) "\03): ")
  (global $S_PATH i32 (i32.const 49813))
  (data (i32.const 49813) "\0drsc/words.txt")
  (global $S_USER i32 (i32.const 49827))
  (data (i32.const 49827) "\04User")
  (global $S_STARTWORD i32 (i32.const 49832))
  (data (i32.const 49832) "\04boat")
  ;; scripted input, consecutive length-prefixed strings
  (global $SCRIPT i32 (i32.const 49837))
  (data (i32.const 49837) "\09alice bob")
  (data (i32.const 49847) "\04coat")
  (data (i32.const 49852) "\03cat")
  (data (i32.const 49856) "\04cart")
  (data (i32.const 49861) "\04dart")
  (data (i32.const 49866) "\04dirt")
  (data (i32.const 49871) "\05dirty")
  (data (i32.const 49877) "\05dusty")


  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; print a length-prefixed string
  (func $put_pstr (param $p i32) (local $n i32) (local $i i32)
    (local.set $n (i32.load8_u (local.get $p)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (i32.add (local.get $p) (i32.const 1)) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- strings ----
  (func $lower (param $c i32) (result i32)
    (if (result i32) (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
      (then (i32.add (local.get $c) (i32.const 32)))
      (else (local.get $c))))

  ;; 1 when the two length-prefixed strings are equal
  (func $wordeq (param $a i32) (param $b i32) (result i32) (local $n i32) (local $i i32)
    (local.set $n (i32.load8_u (local.get $a)))
    (if (i32.ne (local.get $n) (i32.load8_u (local.get $b))) (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.ne (i32.load8_u (i32.add (i32.add (local.get $a) (i32.const 1)) (local.get $i)))
                    (i32.load8_u (i32.add (i32.add (local.get $b) (i32.const 1)) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; -1, 0 or 1 by byte order, a shorter prefix sorting first
  (func $wordcmp (param $a i32) (param $b i32) (result i32)
    (local $la i32) (local $lb i32) (local $n i32) (local $i i32) (local $ca i32) (local $cb i32)
    (local.set $la (i32.load8_u (local.get $a)))
    (local.set $lb (i32.load8_u (local.get $b)))
    (local.set $n (select (local.get $la) (local.get $lb) (i32.lt_u (local.get $la) (local.get $lb))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $ca (i32.load8_u (i32.add (i32.add (local.get $a) (i32.const 1)) (local.get $i))))
        (local.set $cb (i32.load8_u (i32.add (i32.add (local.get $b) (i32.const 1)) (local.get $i))))
        (if (i32.ne (local.get $ca) (local.get $cb))
          (then (return (select (i32.const -1) (i32.const 1) (i32.lt_u (local.get $ca) (local.get $cb))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (i32.lt_u (local.get $la) (local.get $lb)) (then (return (i32.const -1))))
    (if (i32.gt_u (local.get $la) (local.get $lb)) (then (return (i32.const 1))))
    (i32.const 0))

  ;; 1 when t is s with the letter at index i removed
  (func $rem_eq (param $s i32) (param $i i32) (param $t i32) (result i32) (local $n i32) (local $k i32) (local $j i32)
    (local.set $n (i32.load8_u (local.get $s)))
    (if (i32.ne (i32.add (i32.load8_u (local.get $t)) (i32.const 1)) (local.get $n)) (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $n)))
        (if (i32.ne (local.get $k) (local.get $i))
          (then
            (if (i32.ne (i32.load8_u (i32.add (i32.add (local.get $s) (i32.const 1)) (local.get $k)))
                        (i32.load8_u (i32.add (i32.add (local.get $t) (i32.const 1)) (local.get $j))))
              (then (return (i32.const 0))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; ---- the dictionary: a hash set of length-prefixed words ----
  (func $hash (param $p i32) (result i32) (local $n i32) (local $i i32) (local $h i32)
    (local.set $n (i32.load8_u (local.get $p)))
    (local.set $h (i32.const 5381))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $h (i32.add (i32.mul (local.get $h) (i32.const 33))
                               (i32.load8_u (i32.add (i32.add (local.get $p) (i32.const 1)) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.and (local.get $h) (i32.const 0xfffff)))

  (func $dic_has (param $p i32) (result i32) (local $idx i32) (local $e i32)
    (local.set $idx (call $hash (local.get $p)))
    (loop $probe
      (local.set $e (i32.load (i32.add (i32.const 0xa20000) (i32.shl (local.get $idx) (i32.const 2)))))
      (if (i32.eqz (local.get $e)) (then (return (i32.const 0))))
      (if (call $wordeq (local.get $e) (local.get $p)) (then (return (i32.const 1))))
      (local.set $idx (i32.and (i32.add (local.get $idx) (i32.const 1)) (i32.const 0xfffff)))
      (br $probe))
    (i32.const 0))

  ;; add the word just written at $store; keep it only when it is new
  (func $dic_add_stored (local $p i32) (local $idx i32) (local $e i32)
    (local.set $p (global.get $store))
    (local.set $idx (call $hash (local.get $p)))
    (loop $probe
      (local.set $e (i32.load (i32.add (i32.const 0xa20000) (i32.shl (local.get $idx) (i32.const 2)))))
      (if (i32.eqz (local.get $e))
        (then
          (i32.store (i32.add (i32.const 0xa20000) (i32.shl (local.get $idx) (i32.const 2))) (local.get $p))
          (i32.store (i32.add (i32.const 0xe20000) (i32.shl (global.get $nwords) (i32.const 2))) (local.get $p))
          (global.set $nwords (i32.add (global.get $nwords) (i32.const 1)))
          (global.set $store (i32.add (global.get $store) (i32.add (i32.const 1) (i32.load8_u (local.get $p)))))
          (return)))
      (if (call $wordeq (local.get $e) (local.get $p)) (then (return)))
      (local.set $idx (i32.and (i32.add (local.get $idx) (i32.const 1)) (i32.const 0xfffff)))
      (br $probe)))

  ;; read rsc/words.txt into memory at 0x10000; returns its size, or -1 when it cannot be opened
  (func $read_file (result i32) (local $fd i32) (local $total i32) (local $n i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.add (global.get $S_PATH) (i32.const 1))
            (i32.load8_u (global.get $S_PATH)) (i32.const 0)
            (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const -1))))
    (local.set $fd (i32.load (i32.const 12)))
    (loop $more
      (i32.store (i32.const 0) (i32.add (i32.const 0x10000) (local.get $total)))
      (i32.store (i32.const 4) (i32.sub (i32.const 0x500000) (local.get $total)))
      (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
      (local.set $n (i32.load (i32.const 8)))
      (local.set $total (i32.add (local.get $total) (local.get $n)))
      (br_if $more (i32.ne (local.get $n) (i32.const 0))))
    (drop (call $fd_close (local.get $fd)))
    (local.get $total))

  ;; keep the lower-case words of three or more a-z letters (the rest of each line trimmed of blanks)
  (func $load_dictionary (param $size i32)
    (local $pos i32) (local $end i32) (local $ls i32) (local $le i32) (local $i i32) (local $c i32) (local $ok i32)
    (local $dst i32)
    (loop $lines
      (if (i32.ge_u (local.get $pos) (local.get $size)) (then (return)))
      ;; find the end of the line
      (local.set $end (local.get $pos))
      (block $found
        (loop $scan
          (br_if $found (i32.ge_u (local.get $end) (local.get $size)))
          (br_if $found (i32.eq (i32.load8_u (i32.add (i32.const 0x10000) (local.get $end))) (i32.const 10)))
          (local.set $end (i32.add (local.get $end) (i32.const 1)))
          (br $scan)))
      (local.set $ls (local.get $pos))
      (local.set $le (local.get $end))
      (local.set $pos (i32.add (local.get $end) (i32.const 1)))
      ;; trim blanks (space, tab, CR) at both ends
      (block $t1
        (loop $trim1
          (br_if $t1 (i32.ge_u (local.get $ls) (local.get $le)))
          (local.set $c (i32.load8_u (i32.add (i32.const 0x10000) (local.get $ls))))
          (br_if $t1 (i32.eqz (i32.or (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 9)))
                                      (i32.eq (local.get $c) (i32.const 13)))))
          (local.set $ls (i32.add (local.get $ls) (i32.const 1)))
          (br $trim1)))
      (block $t2
        (loop $trim2
          (br_if $t2 (i32.ge_u (local.get $ls) (local.get $le)))
          (local.set $c (i32.load8_u (i32.add (i32.const 0x10000) (i32.sub (local.get $le) (i32.const 1)))))
          (br_if $t2 (i32.eqz (i32.or (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 9)))
                                      (i32.eq (local.get $c) (i32.const 13)))))
          (local.set $le (i32.sub (local.get $le) (i32.const 1)))
          (br $trim2)))
      ;; lower-case it into the word store, checking that every letter is a-z
      (if (i32.ge_u (i32.sub (local.get $le) (local.get $ls)) (i32.const 3))
        (then
          (local.set $ok (i32.const 1))
          (local.set $dst (i32.add (global.get $store) (i32.const 1)))
          (local.set $i (local.get $ls))
          (block $bad
            (loop $letters
              (br_if $bad (i32.ge_u (local.get $i) (local.get $le)))
              (local.set $c (call $lower (i32.load8_u (i32.add (i32.const 0x10000) (local.get $i)))))
              (if (i32.or (i32.lt_u (local.get $c) (i32.const 97)) (i32.gt_u (local.get $c) (i32.const 122)))
                (then (local.set $ok (i32.const 0)) (br $bad)))
              (i32.store8 (local.get $dst) (local.get $c))
              (local.set $dst (i32.add (local.get $dst) (i32.const 1)))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $letters)))
          (if (local.get $ok)
            (then
              (i32.store8 (global.get $store) (i32.sub (local.get $le) (local.get $ls)))
              (call $dic_add_stored)))))
      (br $lines)))

  ;; ---- the game ----
  (func $in_hist (param $w i32) (result i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $hist_n)))
        (if (call $wordeq (i32.load (i32.add (i32.const 0x4000) (i32.shl (local.get $i) (i32.const 2)))) (local.get $w))
          (then (return (i32.const 1))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; Is word a valid wordiff from the last word played? Prints the reason when comment is 1.
  (func $is_wordiff (param $word i32) (param $comment i32) (result i32)
    (local $prev i32) (local $wl i32) (local $pl i32) (local $i i32) (local $ok i32) (local $extra i32) (local $d i32)
    (if (i32.eqz (call $dic_has (local.get $word)))
      (then
        (if (local.get $comment) (then (call $put_pstr (global.get $S_M1))))
        (return (i32.const 0))))
    (if (call $in_hist (local.get $word))
      (then
        (if (local.get $comment) (then (call $put_pstr (global.get $S_M2))))
        (return (i32.const 0))))
    (local.set $prev (i32.load (i32.add (i32.const 0x4000) (i32.shl (i32.sub (global.get $hist_n) (i32.const 1)) (i32.const 2)))))
    (local.set $wl (i32.load8_u (local.get $word)))
    (local.set $pl (i32.load8_u (local.get $prev)))
    (if (i32.lt_u (local.get $wl) (local.get $pl))
      (then
        ;; removal of one letter
        (block $done
          (loop $next
            (br_if $done (i32.ge_u (local.get $i) (local.get $pl)))
            (if (call $rem_eq (local.get $prev) (local.get $i) (local.get $word))
              (then (local.set $ok (i32.const 1)) (br $done)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $next)))
        (if (i32.and (i32.eqz (local.get $ok)) (local.get $comment))
          (then (call $put_pstr (global.get $S_M3))))
        (return (local.get $ok))))
    (if (i32.gt_u (local.get $wl) (local.get $pl))
      (then
        ;; insertion of one letter: the letters of word beyond those of prev must be exactly one
        (local.set $i (i32.const 0))
        (loop $zero
          (i32.store (i32.add (i32.const 0x8800) (i32.shl (local.get $i) (i32.const 2))) (i32.const 0))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $zero (i32.lt_u (local.get $i) (i32.const 26))))
        (local.set $i (i32.const 0))
        (block $d1
          (loop $n1
            (br_if $d1 (i32.ge_u (local.get $i) (local.get $wl)))
            (local.set $d (i32.add (i32.const 0x8800) (i32.shl (i32.sub (i32.load8_u (i32.add (i32.add (local.get $word) (i32.const 1)) (local.get $i))) (i32.const 97)) (i32.const 2))))
            (i32.store (local.get $d) (i32.add (i32.load (local.get $d)) (i32.const 1)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $n1)))
        (local.set $i (i32.const 0))
        (block $d2
          (loop $n2
            (br_if $d2 (i32.ge_u (local.get $i) (local.get $pl)))
            (local.set $d (i32.add (i32.const 0x8800) (i32.shl (i32.sub (i32.load8_u (i32.add (i32.add (local.get $prev) (i32.const 1)) (local.get $i))) (i32.const 97)) (i32.const 2))))
            (i32.store (local.get $d) (i32.sub (i32.load (local.get $d)) (i32.const 1)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $n2)))
        (local.set $i (i32.const 0))
        (block $d3
          (loop $n3
            (br_if $d3 (i32.ge_u (local.get $i) (i32.const 26)))
            (local.set $d (i32.load (i32.add (i32.const 0x8800) (i32.shl (local.get $i) (i32.const 2)))))
            (if (i32.gt_s (local.get $d) (i32.const 0))
              (then (local.set $extra (i32.add (local.get $extra) (local.get $d)))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $n3)))
        (if (i32.ne (local.get $extra) (i32.const 1))
          (then
            (if (local.get $comment) (then (call $put_pstr (global.get $S_M4))))
            (return (i32.const 0))))
        (local.set $i (i32.const 0))
        (block $done
          (loop $next
            (br_if $done (i32.ge_u (local.get $i) (local.get $wl)))
            (if (call $rem_eq (local.get $word) (local.get $i) (local.get $prev))
              (then (local.set $ok (i32.const 1)) (br $done)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $next)))
        (if (i32.and (i32.eqz (local.get $ok)) (local.get $comment))
          (then (call $put_pstr (global.get $S_M5))))
        (return (local.get $ok))))
    ;; change of exactly one letter
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $wl)))
        (if (i32.ne (i32.load8_u (i32.add (i32.add (local.get $word) (i32.const 1)) (local.get $i)))
                    (i32.load8_u (i32.add (i32.add (local.get $prev) (i32.const 1)) (local.get $i))))
          (then (local.set $extra (i32.add (local.get $extra) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (i32.ne (local.get $extra) (i32.const 1))
      (then
        (if (local.get $comment) (then (call $put_pstr (global.get $S_M6))))
        (return (i32.const 0))))
    (i32.const 1))

  ;; Stand-in for reading a line: print the next scripted line (the prompt is already printed) and return it.
  (func $read_line (result i32) (local $p i32)
    (local.set $p (global.get $script))
    (global.set $script (i32.add (local.get $p) (i32.add (i32.const 1) (i32.load8_u (local.get $p)))))
    (call $put_pstr (local.get $p))
    (call $putc (i32.const 10))
    (local.get $p))

  ;; copy a length-prefixed line into the word buffer at 0x8400, trimmed of blanks and lower-cased
  (func $normalise (param $p i32)
    (local $n i32) (local $s i32) (local $e i32) (local $i i32)
    (local.set $n (i32.load8_u (local.get $p)))
    (local.set $e (local.get $n))
    (block $t1
      (loop $trim1
        (br_if $t1 (i32.ge_u (local.get $s) (local.get $e)))
        (br_if $t1 (i32.ne (i32.load8_u (i32.add (i32.add (local.get $p) (i32.const 1)) (local.get $s))) (i32.const 32)))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $trim1)))
    (block $t2
      (loop $trim2
        (br_if $t2 (i32.ge_u (local.get $s) (local.get $e)))
        (br_if $t2 (i32.ne (i32.load8_u (i32.add (i32.add (local.get $p) (i32.const 1)) (i32.sub (local.get $e) (i32.const 1)))) (i32.const 32)))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (br $trim2)))
    (i32.store8 (i32.const 0x8400) (i32.sub (local.get $e) (local.get $s)))
    (local.set $i (local.get $s))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $e)))
        (i32.store8 (i32.add (i32.const 0x8401) (i32.sub (local.get $i) (local.get $s)))
          (call $lower (i32.load8_u (i32.add (i32.add (local.get $p) (i32.const 1)) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; split the players' line into capitalised names; returns how many
  (func $get_players (param $line i32) (result i32)
    (local $n i32) (local $i i32) (local $c i32) (local $np i32) (local $dst i32) (local $start i32) (local $len i32) (local $k i32)
    (local.set $n (i32.load8_u (local.get $line)))
    (local.set $dst (i32.const 0x9100))
    (loop $names
      ;; skip blanks
      (block $s
        (loop $skip
          (br_if $s (i32.ge_u (local.get $i) (local.get $n)))
          (br_if $s (i32.ne (i32.load8_u (i32.add (i32.add (local.get $line) (i32.const 1)) (local.get $i))) (i32.const 32)))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $skip)))
      (if (i32.lt_u (local.get $i) (local.get $n))
        (then
          (local.set $start (local.get $i))
          (block $e
            (loop $word
              (br_if $e (i32.ge_u (local.get $i) (local.get $n)))
              (br_if $e (i32.eq (i32.load8_u (i32.add (i32.add (local.get $line) (i32.const 1)) (local.get $i))) (i32.const 32)))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $word)))
          (local.set $len (i32.sub (local.get $i) (local.get $start)))
          (i32.store (i32.add (i32.const 0x9000) (i32.shl (local.get $np) (i32.const 2))) (local.get $dst))
          (i32.store8 (local.get $dst) (local.get $len))
          (local.set $k (i32.const 0))
          (block $c
            (loop $copy
              (br_if $c (i32.ge_u (local.get $k) (local.get $len)))
              (local.set $c (call $lower (i32.load8_u (i32.add (i32.add (i32.add (local.get $line) (i32.const 1)) (local.get $start)) (local.get $k)))))
              (if (i32.eqz (local.get $k)) (then (local.set $c (i32.sub (local.get $c) (i32.const 32)))))
              (i32.store8 (i32.add (i32.add (local.get $dst) (i32.const 1)) (local.get $k)) (local.get $c))
              (local.set $k (i32.add (local.get $k) (i32.const 1)))
              (br $copy)))
          (local.set $dst (i32.add (local.get $dst) (i32.add (local.get $len) (i32.const 1))))
          (local.set $np (i32.add (local.get $np) (i32.const 1)))
          (br $names))))
    (if (i32.eqz (local.get $np))
      (then
        (i32.store (i32.const 0x9000) (global.get $S_USER))
        (local.set $np (i32.const 1))))
    (local.get $np))

  ;; insertion sort of the n word pointers at 0x4200 into byte order
  (func $sort_found (param $n i32) (local $i i32) (local $j i32) (local $v i32) (local $o i32)
    (local.set $i (i32.const 1))
    (block $done
      (loop $outer
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $v (i32.load (i32.add (i32.const 0x4200) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $j (local.get $i))
        (block $place
          (loop $shift
            (br_if $place (i32.eqz (local.get $j)))
            (local.set $o (i32.load (i32.add (i32.const 0x4200) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 2)))))
            (br_if $place (i32.le_s (call $wordcmp (local.get $o) (local.get $v)) (i32.const 0)))
            (i32.store (i32.add (i32.const 0x4200) (i32.shl (local.get $j) (i32.const 2))) (local.get $o))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $shift)))
        (i32.store (i32.add (i32.const 0x4200) (i32.shl (local.get $j) (i32.const 2))) (local.get $v))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer))))

  (func $main (local $size i32) (local $np i32) (local $turn i32) (local $name i32) (local $line i32) (local $i i32)
    (local $w i32) (local $nfound i32) (local $n i32) (local $len i32)
    (global.set $script (global.get $SCRIPT))
    (call $put_pstr (global.get $S_HDR1))
    (call $put_pstr (global.get $S_HDR2))
    (call $put_pstr (global.get $S_HDR3))
    (call $put_pstr (global.get $S_HDR4))
    (call $put_pstr (global.get $S_INIT))
    (local.set $size (call $read_file))
    (if (i32.ge_s (local.get $size) (i32.const 0)) (then (call $load_dictionary (local.get $size))))
    (if (i32.eqz (global.get $nwords))
      (then
        (call $put_pstr (global.get $S_NODIC))
        (call $flush)
        (return)))
    ;; The start word must be three or four letters long
    (if (i32.eqz (call $dic_has (global.get $S_STARTWORD))) (then (unreachable)))
    (local.set $len (i32.load8_u (global.get $S_STARTWORD)))
    (if (i32.and (i32.ne (local.get $len) (i32.const 3)) (i32.ne (local.get $len) (i32.const 4))) (then (unreachable)))
    (i32.store (i32.const 0x4000) (global.get $S_STARTWORD))
    (global.set $hist_n (i32.const 1))

    (call $put_pstr (global.get $S_PROMPT))
    (local.set $np (call $get_players (call $read_line)))
    (call $put_pstr (global.get $S_START))
    (call $put_pstr (global.get $S_STARTWORD))
    (call $putc (i32.const 10))

    (loop $game
      (local.set $name (i32.load (i32.add (i32.const 0x9000) (i32.shl (i32.rem_u (local.get $turn) (local.get $np)) (i32.const 2)))))
      (local.set $turn (i32.add (local.get $turn) (i32.const 1)))
      (call $put_pstr (local.get $name))
      (call $put_pstr (global.get $S_PAR1))
      (call $put_pstr (i32.load (i32.add (i32.const 0x4000) (i32.shl (i32.sub (global.get $hist_n) (i32.const 1)) (i32.const 2)))))
      (call $put_pstr (global.get $S_PAR2))
      (call $normalise (call $read_line))
      (if (call $is_wordiff (i32.const 0x8400) (i32.const 1))
        (then
          ;; keep a copy of the word in the history
          (local.set $len (i32.add (i32.load8_u (i32.const 0x8400)) (i32.const 1)))
          (i32.store (i32.add (i32.const 0x4000) (i32.shl (global.get $hist_n) (i32.const 2))) (global.get $hs))
          (local.set $i (i32.const 0))
          (block $copied
            (loop $copy
              (br_if $copied (i32.ge_u (local.get $i) (local.get $len)))
              (i32.store8 (i32.add (global.get $hs) (local.get $i)) (i32.load8_u (i32.add (i32.const 0x8400) (local.get $i))))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $copy)))
          (global.set $hs (i32.add (global.get $hs) (local.get $len)))
          (global.set $hist_n (i32.add (global.get $hist_n) (i32.const 1)))
          (br $game)))
      (call $put_pstr (global.get $S_OVER1))
      (call $put_pstr (local.get $name))
      (call $put_pstr (global.get $S_OVER2))
      ;; valid alternative words, in alphabetical order, at most ten of them
      (local.set $i (i32.const 0))
      (block $scanned
        (loop $scan
          (br_if $scanned (i32.ge_u (local.get $i) (global.get $nwords)))
          (local.set $w (i32.load (i32.add (i32.const 0xe20000) (i32.shl (local.get $i) (i32.const 2)))))
          (if (i32.eqz (call $in_hist (local.get $w)))
            (then
              (if (call $is_wordiff (local.get $w) (i32.const 0))
                (then
                  (i32.store (i32.add (i32.const 0x4200) (i32.shl (local.get $nfound) (i32.const 2))) (local.get $w))
                  (local.set $nfound (i32.add (local.get $nfound) (i32.const 1)))))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $scan)))
      (call $sort_found (local.get $nfound))
      (if (i32.gt_u (local.get $nfound) (i32.const 0))
        (then
          (call $put_pstr (global.get $S_USED))
          (local.set $n (select (local.get $nfound) (i32.const 10) (i32.lt_u (local.get $nfound) (i32.const 10))))
          (local.set $i (i32.const 0))
          (block $listed
            (loop $list
              (br_if $listed (i32.ge_u (local.get $i) (local.get $n)))
              (if (i32.gt_u (local.get $i) (i32.const 0)) (then (call $put_pstr (global.get $S_COMMA))))
              (call $put_pstr (i32.load (i32.add (i32.const 0x4200) (i32.shl (local.get $i) (i32.const 2)))))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $list)))
          (call $putc (i32.const 10)))))
    (call $flush))

  (export "_start" (func $main))
)
