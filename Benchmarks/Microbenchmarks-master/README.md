# Microbenchmarks

This is a collection of micro-benchmarks used to compare Julia's performance against
that of other languages.
It was formerly part of the Julia source tree.
The results of these benchmarks are used to generate the performance graph on the
[Julia benchmarks page](https://julialang.org/benchmarks).

## Running benchmarks

This repository assumes that Julia has been built from source and that there exists
an environment variable `JULIAHOME` that points to the root of the Julia source tree.
This can also be set when invoking `make`, e.g. `make JULIAHOME=path/to/julia`.

To build binaries and run the benchmarks, simply run `make`.
Note that this refers to GNU Make, so BSD users will need to run `gmake`.

## Nothing is installed for you

This copy differs from the original: it does not download or install software, and it sends no results to a server.
Install what you want to measure yourself, before running `make`:

* dSFMT, with `DSFMTDIR` pointing to its source folder, and OpenBLAS
* Go: the packages `gonum.org/v1/gonum` and `gonum.org/v1/netlib`, in `gopath/`
* Java and Rust: the packages named in `java/pom.xml` and `rust/Cargo.toml`, in Maven's and Cargo's own caches, and
  the Rust version named in `rust/rust-toolchain`
* Lua: ULua with its `time`, `sci` and `sci-lang` packages, in `lua/ulua/`
* Python: NumPy

Scala has no rule in the `Makefile`, because its build tool sbt always loads files from the web.

## Included languages:

* C
* Fortran
* Go
* Java
* JavaScript
* Julia
* LuaJIT
* Mathematica
* Matlab
* Python
* R
* Rust
* Scala
