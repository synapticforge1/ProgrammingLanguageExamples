;; Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
;; Transliterated from main_go.go (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
;; Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
;; WASI preview 1: run it with the folder preopened (fd 3), wasmtime run --dir . main_wasm.wat
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))

  ;; Memory layout:
  ;;   0..7    iovec    8..11 byte-count result    12..15 opened fd
  ;;   64..84  colours, 3 bytes for each cluster, then 9 9 9 for the background
  ;;   128..   NUL-terminated texts
  ;;   1024..  origins, 6 x (x f64, y f64)
  ;;   1280..  means, 6 x (x f64, y f64, number of points i32, 4 unused)
  ;;   1536..  distance sums, 6 x f64
  ;;   4096..  points, 30000 x (x f64, y f64, cluster number i32, 4 unused)
  ;;   724096.. squared distances, 30000 x f64
  ;;   964096.. image, 360 x 260 cluster numbers of 1 byte (6 is the background)
  ;;   1057792.. output buffer (a PPM of about 562,000 bytes, or the printed text)
  (memory (export "memory") 25)
  (data (i32.const 82) "\09\09\09")
  (data (i32.const 128) "origin.ppm\00")
  (data (i32.const 144) "clusters.ppm\00")
  (data (i32.const 160) "P3\0a360 260\0a9\0a\00")
  (data (i32.const 176) "Wrote \00")
  (data (i32.const 184) ": 360x260, checksum \00")
  (data (i32.const 208) "\0aData set origins:\0a    x      y\0a\00")
  (data (i32.const 256) "\0aCluster centroids, mean distance from centroid, number of points:\0a    x      y  distance  points\0a\00")

  (global $k i32 (i32.const 6))
  (global $n_points i32 (i32.const 30000))
  (global $points i32 (i32.const 4096))
  (global $points_end i32 (i32.const 724096))
  (global $image i32 (i32.const 964096))
  (global $out_start i32 (i32.const 1057792))
  (global $out (mut i32) (i32.const 1057792))
  (global $state (mut i64) (i64.const 1))
  (global $d_min (mut f64) (f64.const 0))   ;; second result of $nearest

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_cstr (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $digits (param $n i32) (result i32)
    (if (result i32) (i32.ge_u (local.get $n) (i32.const 10))
      (then (i32.add (i32.const 1) (call $digits (i32.div_u (local.get $n) (i32.const 10)))))
      (else (i32.const 1))))

  (func $put_int (param $n i32)
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  (func $put_spaces (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $n) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  ;; A number with one decimal, right-aligned.
  (func $put_fixed (param $v f64) (param $width i32) (local $tenths i32) (local $minus i32)
    (local.set $tenths (i32.trunc_f64_u
      (f64.add (f64.mul (f64.abs (local.get $v)) (f64.const 10)) (f64.const 0.5))))
    (local.set $minus (i32.and
      (f64.lt (local.get $v) (f64.const 0))
      (i32.gt_u (local.get $tenths) (i32.const 0))))
    (call $put_spaces (i32.sub (local.get $width)
      (i32.add (i32.add (local.get $minus) (i32.const 2))
        (call $digits (i32.div_u (local.get $tenths) (i32.const 10))))))
    (if (local.get $minus) (then (call $putc (i32.const 45))))
    (call $put_int (i32.div_u (local.get $tenths) (i32.const 10)))
    (call $putc (i32.const 46))
    (call $put_int (i32.rem_u (local.get $tenths) (i32.const 10))))

  ;; Write the output buffer to a file descriptor and empty it.
  (func $flush (param $fd i32) (local $from i32)
    (local.set $from (global.get $out_start))
    (loop $rest
      (i32.store (i32.const 0) (local.get $from))
      (i32.store (i32.const 4) (i32.sub (global.get $out) (local.get $from)))
      (if (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8))
        (then (unreachable)))
      (local.set $from (i32.add (local.get $from) (i32.load (i32.const 8))))
      (br_if $rest (i32.lt_u (local.get $from) (global.get $out))))
    (global.set $out (global.get $out_start)))

  ;; ---- random numbers ----
  (func $next_state (result i64)
    (global.set $state
      (i64.rem_u (i64.mul (global.get $state) (i64.const 48271)) (i64.const 2147483647)))
    (global.get $state))

  (func $rand_float (result f64)
    (f64.div (f64.convert_i64_u (call $next_state)) (f64.const 2147483647)))

  (func $rand_int (param $n i32) (result i32)
    (i32.wrap_i64 (i64.rem_u (call $next_state) (i64.extend_i32_u (local.get $n)))))

  ;; A normal value with standard deviation 30, rounded to 1/16.
  (func $gauss_on_grid (param $mean f64) (result f64) (local $i i32) (local $total i64) (local $v f64)
    (loop $next
      (local.set $total (i64.add (local.get $total) (call $next_state)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 12))))
    (local.set $v (f64.add (local.get $mean)
      (f64.mul (f64.const 30)
        (f64.sub (f64.div (f64.convert_i64_u (local.get $total)) (f64.const 2147483647)) (f64.const 6)))))
    (f64.div (f64.floor (f64.add (f64.mul (local.get $v) (f64.const 16)) (f64.const 0.5))) (f64.const 16)))

  ;; ---- addresses ----
  (func $origin (param $i i32) (result i32)
    (i32.add (i32.const 1024) (i32.mul (local.get $i) (i32.const 16))))
  (func $mean (param $i i32) (result i32)
    (i32.add (i32.const 1280) (i32.mul (local.get $i) (i32.const 24))))
  (func $dist (param $i i32) (result i32)
    (i32.add (i32.const 1536) (i32.mul (local.get $i) (i32.const 8))))
  (func $d2 (param $j i32) (result i32)
    (i32.add (i32.const 724096) (i32.mul (local.get $j) (i32.const 8))))

  ;; 6 origins in a box of 300 x 200, and 5000 points normally distributed around each.
  (func $gen_ec_data (local $i i32) (local $j i32) (local $o i32) (local $p i32)
    (local.set $p (global.get $points))
    (loop $clusters
      (local.set $o (call $origin (local.get $i)))
      (f64.store (local.get $o) (f64.mul (call $rand_float) (f64.const 300)))
      (f64.store offset=8 (local.get $o) (f64.mul (call $rand_float) (f64.const 200)))
      (local.set $j (i32.div_u (global.get $n_points) (global.get $k)))
      (loop $each
        (f64.store (local.get $p) (call $gauss_on_grid (f64.load (local.get $o))))
        (f64.store offset=8 (local.get $p) (call $gauss_on_grid (f64.load offset=8 (local.get $o))))
        (i32.store offset=16 (local.get $p) (local.get $i))
        (local.set $p (i32.add (local.get $p) (i32.const 24)))
        (br_if $each (local.tee $j (i32.sub (local.get $j) (i32.const 1)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $clusters (i32.lt_u (local.get $i) (global.get $k)))))

  ;; Squared distance between point $p and mean $m (addresses).
  (func $dist2 (param $p i32) (param $m i32) (result f64) (local $x f64) (local $y f64)
    (local.set $x (f64.sub (f64.load (local.get $p)) (f64.load (local.get $m))))
    (local.set $y (f64.sub (f64.load offset=8 (local.get $p)) (f64.load offset=8 (local.get $m))))
    (f64.add (f64.mul (local.get $x) (local.get $x)) (f64.mul (local.get $y) (local.get $y))))

  ;; The index of the nearest of the first $n means to point $p; $d_min gets the squared distance to it.
  (func $nearest (param $p i32) (param $n i32) (result i32) (local $i i32) (local $i_min i32) (local $d f64)
    (global.set $d_min (f64.const inf))
    (loop $next
      (local.set $d (call $dist2 (local.get $p) (call $mean (local.get $i))))
      (if (f64.lt (local.get $d) (global.get $d_min))
        (then
          (global.set $d_min (local.get $d))
          (local.set $i_min (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (local.get $n))))
    (local.get $i_min))

  ;; Copy point number $j to mean $i.
  (func $seed (param $i i32) (param $j i32)
    (memory.copy (call $mean (local.get $i))
      (i32.add (global.get $points) (i32.mul (local.get $j) (i32.const 24))) (i32.const 16)))

  ;; The ++ part: generates the initial means for the k-means algorithm.
  (func $kmpp_seeds (local $i i32) (local $j i32) (local $p i32) (local $sum f64) (local $target f64)
    (call $seed (i32.const 0) (call $rand_int (global.get $n_points)))
    (local.set $i (i32.const 1))
    (loop $clusters
      (local.set $sum (f64.const 0))
      (local.set $j (i32.const 0))
      (local.set $p (global.get $points))
      (loop $each
        (drop (call $nearest (local.get $p) (local.get $i)))
        (f64.store (call $d2 (local.get $j)) (global.get $d_min))
        (local.set $sum (f64.add (local.get $sum) (global.get $d_min)))
        (local.set $p (i32.add (local.get $p) (i32.const 24)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $each (i32.lt_u (local.get $j) (global.get $n_points))))
      (local.set $target (f64.mul (call $rand_float) (local.get $sum)))
      (local.set $j (i32.const 0))
      (local.set $sum (f64.load (call $d2 (i32.const 0))))
      (block $found
        (loop $search
          (br_if $found (i32.eqz (f64.lt (local.get $sum) (local.get $target))))
          (local.set $j (i32.add (local.get $j) (i32.const 1)))
          (local.set $sum (f64.add (local.get $sum) (f64.load (call $d2 (local.get $j)))))
          (br $search)))
      (call $seed (local.get $i) (local.get $j))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $clusters (i32.lt_u (local.get $i) (global.get $k)))))

  ;; The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0.
  (func $centroids (local $p i32) (local $m i32) (local $i i32) (local $n i32)
    (memory.fill (call $mean (i32.const 0)) (i32.const 0) (i32.mul (global.get $k) (i32.const 24)))
    (local.set $p (global.get $points))
    (loop $each
      (local.set $m (call $mean (i32.load offset=16 (local.get $p))))
      (f64.store (local.get $m) (f64.add (f64.load (local.get $m)) (f64.load (local.get $p))))
      (f64.store offset=8 (local.get $m)
        (f64.add (f64.load offset=8 (local.get $m)) (f64.load offset=8 (local.get $p))))
      (i32.store offset=16 (local.get $m) (i32.add (i32.load offset=16 (local.get $m)) (i32.const 1)))
      (local.set $p (i32.add (local.get $p) (i32.const 24)))
      (br_if $each (i32.lt_u (local.get $p) (global.get $points_end))))
    (loop $clusters
      (local.set $m (call $mean (local.get $i)))
      (local.set $n (i32.load offset=16 (local.get $m)))
      (if (local.get $n)
        (then
          (f64.store (local.get $m)
            (f64.div (f64.load (local.get $m)) (f64.convert_i32_u (local.get $n))))
          (f64.store offset=8 (local.get $m)
            (f64.div (f64.load offset=8 (local.get $m)) (f64.convert_i32_u (local.get $n))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $clusters (i32.lt_u (local.get $i) (global.get $k)))))

  ;; Moves each point to its nearest mean and returns how many points changed their cluster.
  (func $assign (result i32) (local $p i32) (local $c i32) (local $changes i32)
    (local.set $p (global.get $points))
    (loop $each
      (local.set $c (call $nearest (local.get $p) (global.get $k)))
      (if (i32.ne (local.get $c) (i32.load offset=16 (local.get $p)))
        (then
          (local.set $changes (i32.add (local.get $changes) (i32.const 1)))
          (i32.store offset=16 (local.get $p) (local.get $c))))
      (local.set $p (i32.add (local.get $p) (i32.const 24)))
      (br_if $each (i32.lt_u (local.get $p) (global.get $points_end))))
    (local.get $changes))

  ;; Lloyd's algorithm; the means hold the seeds at the start and the centroids at the end.
  (func $k_means
    (drop (call $assign))
    (loop $again
      (call $centroids)
      (br_if $again (call $assign))))

  ;; Draw the points and write the image; $name is the file name, $len its length.
  (func $vis (param $name i32) (param $len i32)
    (local $i i32) (local $j i32) (local $p i32) (local $x i32) (local $y i32) (local $v i32) (local $checksum i32)
    (loop $colours
      (i32.store8 offset=64 (local.get $i) (call $rand_int (i32.const 10)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $colours (i32.lt_u (local.get $i) (i32.mul (global.get $k) (i32.const 3)))))
    (memory.fill (global.get $image) (global.get $k) (i32.const 93600))
    (local.set $p (global.get $points))
    (loop $each
      (local.set $x (i32.add (i32.trunc_f64_s (f64.floor (f64.load (local.get $p)))) (i32.const 30)))
      (local.set $y (i32.add
        (i32.trunc_f64_s (f64.floor (f64.sub (f64.const 200) (f64.load offset=8 (local.get $p)))))
        (i32.const 30)))
      ;; unsigned comparisons also refuse negative numbers
      (if (i32.and (i32.lt_u (local.get $x) (i32.const 360)) (i32.lt_u (local.get $y) (i32.const 260)))
        (then (i32.store8
          (i32.add (global.get $image) (i32.add (i32.mul (local.get $y) (i32.const 360)) (local.get $x)))
          (i32.load offset=16 (local.get $p)))))
      (local.set $p (i32.add (local.get $p) (i32.const 24)))
      (br_if $each (i32.lt_u (local.get $p) (global.get $points_end))))

    (call $put_cstr (i32.const 160))
    (local.set $i (i32.const 0))
    (loop $pixels
      (local.set $p (i32.mul (i32.const 3) (i32.load8_u (i32.add (global.get $image) (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (local.set $j (i32.const 0))
      (loop $values
        (local.set $v (i32.load8_u offset=64 (i32.add (local.get $p) (local.get $j))))
        (call $putc (i32.add (i32.const 48) (local.get $v)))
        (local.set $checksum (i32.rem_u
          (i32.add (i32.mul (local.get $checksum) (i32.const 31)) (local.get $v))
          (i32.const 1000003)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        ;; a line break after each row, a space between values
        (call $putc (select (i32.const 10) (i32.const 32)
          (i32.and (i32.eq (local.get $j) (i32.const 3)) (i32.eqz (i32.rem_u (local.get $i) (i32.const 360))))))
        (br_if $values (i32.lt_u (local.get $j) (i32.const 3))))
      (br_if $pixels (i32.lt_u (local.get $i) (i32.const 93600))))

    ;; oflags 9 creates or empties the file; right 64 is fd_write
    (if (call $path_open (i32.const 3) (i32.const 0) (local.get $name) (local.get $len) (i32.const 9)
          (i64.const 64) (i64.const 0) (i32.const 0) (i32.const 12))
      (then (unreachable)))
    (call $flush (i32.load (i32.const 12)))
    (drop (call $fd_close (i32.load (i32.const 12))))

    (call $put_cstr (i32.const 176))
    (call $put_cstr (local.get $name))
    (call $put_cstr (i32.const 184))
    (call $put_int (local.get $checksum))
    (call $putc (i32.const 10))
    (call $flush (i32.const 1)))

  (func (export "_start") (local $i i32) (local $p i32) (local $m i32) (local $n i32) (local $d i32)
    (call $gen_ec_data)
    (call $vis (i32.const 128) (i32.const 10))
    (call $put_cstr (i32.const 208))
    (loop $origins
      (call $put_fixed (f64.load (call $origin (local.get $i))) (i32.const 5))
      (call $put_spaces (i32.const 2))
      (call $put_fixed (f64.load offset=8 (call $origin (local.get $i))) (i32.const 5))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $origins (i32.lt_u (local.get $i) (global.get $k))))

    ;; K-means++
    (call $kmpp_seeds)
    (call $k_means)

    (local.set $p (global.get $points))
    (loop $each
      (local.set $i (i32.load offset=16 (local.get $p)))
      (local.set $d (call $dist (local.get $i)))
      (f64.store (local.get $d) (f64.add (f64.load (local.get $d))
        (f64.sqrt (call $dist2 (local.get $p) (call $mean (local.get $i))))))
      (local.set $p (i32.add (local.get $p) (i32.const 24)))
      (br_if $each (i32.lt_u (local.get $p) (global.get $points_end))))

    (call $put_cstr (i32.const 256))
    (local.set $i (i32.const 0))
    (loop $clusters
      (local.set $m (call $mean (local.get $i)))
      (local.set $n (i32.load offset=16 (local.get $m)))
      (call $put_fixed (f64.load (local.get $m)) (i32.const 5))
      (call $put_spaces (i32.const 2))
      (call $put_fixed (f64.load offset=8 (local.get $m)) (i32.const 5))
      (call $put_spaces (i32.const 2))
      ;; an empty cluster has the distance sum 0, which is divided by 1
      (call $put_fixed (f64.div (f64.load (call $dist (local.get $i)))
        (f64.convert_i32_u (select (local.get $n) (i32.const 1) (local.get $n)))) (i32.const 8))
      (call $put_spaces (i32.sub (i32.const 8) (call $digits (local.get $n))))
      (call $put_int (local.get $n))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $clusters (i32.lt_u (local.get $i) (global.get $k))))
    (call $putc (i32.const 10))
    (call $flush (i32.const 1))                      ;; the buffer is used for the image next
    (call $vis (i32.const 144) (i32.const 12))))
