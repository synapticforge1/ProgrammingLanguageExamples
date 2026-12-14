;; Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; The ciphertext is in a data segment (no file is read). Floating point is f64, as in the C version.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7      iovec for fd_write      8..11  bytes-written result
  ;;   64..271   freq f64[26]            512..719  out f64[26]       768..975  accu f64[26]
  ;;   1024..    txt bytes (letters as 0..25)   2048..2079 current key   2112..2143 best key
  ;;   4096..    the ciphertext (data segment, 977 bytes)             8192..  output buffer
  (global $out (mut i32) (i32.const 8192))
  (global $len (mut i32) (i32.const 0))

  (data (i32.const 4096)
    "MOMUD EKAPV TQEFM OEVHP AJMII CDCTI FGYAG JSPXY ALUYM NSMYH"
    "VUXJE LEPXJ FXGCM JHKDZ RYICU HYPUS PGIGM OIYHF WHTCQ KMLRD"
    "ITLXZ LJFVQ GHOLW CUHLO MDSOE KTALU VYLNZ RFGBX PHVGA LWQIS"
    "FGRPH JOOFW GUBYI LAPLA LCAFA AMKLG CETDW VOELJ IKGJB XPHVG"
    "ALWQC SNWBU BYHCU HKOCE XJEYK BQKVY KIIEH GRLGH XEOLW AWFOJ"
    "ILOVV RHPKD WIHKN ATUHN VRYAQ DIVHX FHRZV QWMWV LGSHN NLVZS"
    "JLAKI FHXUF XJLXM TBLQV RXXHR FZXGV LRAJI EXPRV OSMNP KEPDT"
    "LPRWM JAZPK LQUZA ALGZX GVLKL GJTUI ITDSU REZXJ ERXZS HMPST"
    "MTEOE PAPJH SMFNB YVQUZ AALGA YDNMP AQOWT UHDBV TSMUE UIMVH"
    "QGVRW AEFSP EMPVE PKXZY WLKJA GWALT VYYOB YIXOK IHPDS EVLEV"
    "RVSGB JOGYW FHKBL GLXYA MVKIS KIEHY IMAPX UOISK PVAGN MZHPW"
    "TTZPV XFCCD TUHJH WLAPF YULTB UXJLN SIJVV YOVDJ SOLXG TGRVO"
    "SFRII CTMKO JFCQF KTINQ BWVHG TENLH HOGCS PSFPV GJOKM SIFPR"
    "ZPAAS ATPTZ FTPPD PORRF TAXZP KALQA WMIUD BWNCT LEFKO ZQDLX"
    "BUXJL ASIMR PNMBF ZCYLV WAPVF QRHZV ZGZEF KBYIO OFXYE VOWGB"
    "BXVCB XBAWG LQKCM ICRRX MACUO IKHQU AJEGL OIJHH XPVZW JEWBA"
    "FWAML ZZRXJ EKAHV FASMU LVVUT TGK")
  (data (i32.const 3072) "Key: ")
  (data (i32.const 3080) "\0a\0aText: ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; ---- the English letter frequencies ----
  (func $init_freq
    (f64.store (i32.const 64) (f64.const 0.08167))
    (f64.store (i32.const 72) (f64.const 0.01492))
    (f64.store (i32.const 80) (f64.const 0.02782))
    (f64.store (i32.const 88) (f64.const 0.04253))
    (f64.store (i32.const 96) (f64.const 0.12702))
    (f64.store (i32.const 104) (f64.const 0.02228))
    (f64.store (i32.const 112) (f64.const 0.02015))
    (f64.store (i32.const 120) (f64.const 0.06094))
    (f64.store (i32.const 128) (f64.const 0.06966))
    (f64.store (i32.const 136) (f64.const 0.00153))
    (f64.store (i32.const 144) (f64.const 0.00772))
    (f64.store (i32.const 152) (f64.const 0.04025))
    (f64.store (i32.const 160) (f64.const 0.02406))
    (f64.store (i32.const 168) (f64.const 0.06749))
    (f64.store (i32.const 176) (f64.const 0.07507))
    (f64.store (i32.const 184) (f64.const 0.01929))
    (f64.store (i32.const 192) (f64.const 0.00095))
    (f64.store (i32.const 200) (f64.const 0.05987))
    (f64.store (i32.const 208) (f64.const 0.06327))
    (f64.store (i32.const 216) (f64.const 0.09056))
    (f64.store (i32.const 224) (f64.const 0.02758))
    (f64.store (i32.const 232) (f64.const 0.00978))
    (f64.store (i32.const 240) (f64.const 0.02360))
    (f64.store (i32.const 248) (f64.const 0.00150))
    (f64.store (i32.const 256) (f64.const 0.01974))
    (f64.store (i32.const 264) (f64.const 0.00074)))

  (func $freq (param $i i32) (result f64)
    (f64.load (i32.add (i32.const 64) (i32.shl (local.get $i) (i32.const 3)))))

  ;; sum of the 26 doubles at address $a
  (func $sum26 (param $a i32) (result f64) (local $i i32) (local $s f64)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 26)))
        (local.set $s (f64.add (local.get $s)
          (f64.load (i32.add (local.get $a) (i32.shl (local.get $i) (i32.const 3))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $s))

  ;; ---- the algorithm (best_match and freq_every_nth of the C version) ----
  (func $best_match (param $a i32) (result i32)
    (local $s f64) (local $best_fit f64) (local $fit f64) (local $d f64)
    (local $best_rot i32) (local $rot i32) (local $i i32)
    (local.set $s (call $sum26 (local.get $a)))
    (local.set $best_fit (f64.const 1e100))
    (block $rdone
      (loop $rnext
        (br_if $rdone (i32.ge_u (local.get $rot) (i32.const 26)))
        (local.set $fit (f64.const 0))
        (local.set $i (i32.const 0))
        (block $idone
          (loop $inext
            (br_if $idone (i32.ge_u (local.get $i) (i32.const 26)))
            (local.set $d (f64.sub
              (f64.div
                (f64.load (i32.add (local.get $a)
                  (i32.shl (i32.rem_u (i32.add (local.get $i) (local.get $rot)) (i32.const 26)) (i32.const 3))))
                (local.get $s))
              (call $freq (local.get $i))))
            (local.set $fit (f64.add (local.get $fit)
              (f64.div (f64.mul (local.get $d) (local.get $d)) (call $freq (local.get $i)))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $inext)))
        (if (f64.lt (local.get $fit) (local.get $best_fit))
          (then
            (local.set $best_fit (local.get $fit))
            (local.set $best_rot (local.get $rot))))
        (local.set $rot (i32.add (local.get $rot) (i32.const 1)))
        (br $rnext)))
    (local.get $best_rot))

  ;; fills the key at 2048 for this interval and returns the fit
  (func $freq_every_nth (param $interval i32) (result f64)
    (local $j i32) (local $i i32) (local $k i32) (local $rot i32) (local $idx i32)
    (local $s f64) (local $d f64) (local $ret f64)
    ;; zero accu
    (local.set $k (i32.const 0))
    (block $zdone
      (loop $znext
        (br_if $zdone (i32.ge_u (local.get $k) (i32.const 26)))
        (f64.store (i32.add (i32.const 768) (i32.shl (local.get $k) (i32.const 3))) (f64.const 0))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $znext)))
    (block $jdone
      (loop $jnext
        (br_if $jdone (i32.ge_u (local.get $j) (local.get $interval)))
        ;; zero out
        (local.set $k (i32.const 0))
        (block $odone
          (loop $onext
            (br_if $odone (i32.ge_u (local.get $k) (i32.const 26)))
            (f64.store (i32.add (i32.const 512) (i32.shl (local.get $k) (i32.const 3))) (f64.const 0))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $onext)))
        ;; count every interval-th letter starting at j
        (local.set $i (local.get $j))
        (block $cdone
          (loop $cnext
            (br_if $cdone (i32.ge_u (local.get $i) (global.get $len)))
            (local.set $idx (i32.add (i32.const 512)
              (i32.shl (i32.load8_u (i32.add (i32.const 1024) (local.get $i))) (i32.const 3))))
            (f64.store (local.get $idx) (f64.add (f64.load (local.get $idx)) (f64.const 1)))
            (local.set $i (i32.add (local.get $i) (local.get $interval)))
            (br $cnext)))
        (local.set $rot (call $best_match (i32.const 512)))
        (i32.store8 (i32.add (i32.const 2048) (local.get $j)) (i32.add (local.get $rot) (i32.const 65)))
        ;; accu[k] += out[(k + rot) % 26]
        (local.set $k (i32.const 0))
        (block $adone
          (loop $anext
            (br_if $adone (i32.ge_u (local.get $k) (i32.const 26)))
            (local.set $idx (i32.add (i32.const 768) (i32.shl (local.get $k) (i32.const 3))))
            (f64.store (local.get $idx) (f64.add (f64.load (local.get $idx))
              (f64.load (i32.add (i32.const 512)
                (i32.shl (i32.rem_u (i32.add (local.get $k) (local.get $rot)) (i32.const 26)) (i32.const 3))))))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $anext)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $jnext)))
    (local.set $s (call $sum26 (i32.const 768)))
    (local.set $k (i32.const 0))
    (block $fdone
      (loop $fnext
        (br_if $fdone (i32.ge_u (local.get $k) (i32.const 26)))
        (local.set $d (f64.sub
          (f64.div (f64.load (i32.add (i32.const 768) (i32.shl (local.get $k) (i32.const 3)))) (local.get $s))
          (call $freq (local.get $k))))
        (local.set $ret (f64.add (local.get $ret)
          (f64.div (f64.mul (local.get $d) (local.get $d)) (call $freq (local.get $k)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $fnext)))
    (local.get $ret))

  (func $main (export "_start")
    (local $i i32) (local $c i32) (local $j i32) (local $fit f64) (local $best_fit f64) (local $best_len i32)
    (call $init_freq)
    ;; keep only the letters A-Z of the ciphertext, as 0..25
    (block $pdone
      (loop $pnext
        (br_if $pdone (i32.ge_u (local.get $i) (i32.const 977)))
        (local.set $c (i32.load8_u (i32.add (i32.const 4096) (local.get $i))))
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
          (then
            (i32.store8 (i32.add (i32.const 1024) (global.get $len)) (i32.sub (local.get $c) (i32.const 65)))
            (global.set $len (i32.add (global.get $len) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $pnext)))
    ;; try the key lengths 1..26, keep the best fit
    (local.set $best_fit (f64.const 1e100))
    (local.set $j (i32.const 1))
    (block $kdone
      (loop $knext
        (br_if $kdone (i32.gt_u (local.get $j) (i32.const 26)))
        (local.set $fit (call $freq_every_nth (local.get $j)))
        (if (f64.lt (local.get $fit) (local.get $best_fit))
          (then
            (local.set $best_fit (local.get $fit))
            (local.set $best_len (local.get $j))
            (local.set $i (i32.const 0))
            (block $cdone
              (loop $cnext
                (br_if $cdone (i32.ge_u (local.get $i) (local.get $j)))
                (i32.store8 (i32.add (i32.const 2112) (local.get $i))
                  (i32.load8_u (i32.add (i32.const 2048) (local.get $i))))
                (local.set $i (i32.add (local.get $i) (i32.const 1)))
                (br $cnext)))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $knext)))
    ;; Key: <key>\n\nText: <plaintext>\n
    (call $put_str (i32.const 3072) (i32.const 5))
    (call $put_str (i32.const 2112) (local.get $best_len))
    (call $put_str (i32.const 3080) (i32.const 8))
    (local.set $i (i32.const 0))
    (block $ddone
      (loop $dnext
        (br_if $ddone (i32.ge_u (local.get $i) (global.get $len)))
        (call $putc (i32.add (i32.const 65)
          (i32.rem_u
            (i32.add
              (i32.sub (i32.load8_u (i32.add (i32.const 1024) (local.get $i)))
                       (i32.sub (i32.load8_u (i32.add (i32.const 2112) (i32.rem_u (local.get $i) (local.get $best_len)))) (i32.const 65)))
              (i32.const 26))
            (i32.const 26))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $dnext)))
    (call $putc (i32.const 10))
    (call $flush))
)
