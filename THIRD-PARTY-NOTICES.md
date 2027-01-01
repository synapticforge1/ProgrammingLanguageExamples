# Third-party notices

This repository is distributed under the GNU Free Documentation License 1.3 (`LICENSE`), as its examples come
from Rosetta Code (see `ATTRIBUTION.md`); the tooling in `scripts/` is under the MIT License (`scripts/LICENSE`).
The material below comes from other projects and keeps its own licence. Data files copied from elsewhere are
described in a `PROVENANCE.md` beside them.

No compiled binaries are committed: examples are built outside the repository by `scripts/verify.ts`.

## Julia Microbenchmarks

- Where: `Benchmarks/Microbenchmarks-master/`
- Source: <https://github.com/JuliaLang/Microbenchmarks>, an older snapshot of its `master` branch (the flat layout,
  before the per-language folders); the commit was not recorded.
- Licence: MIT, Copyright (c) 2009-2018 Jeff Bezanson, Stefan Karpinski, Viral B. Shah, and other contributors.
  The full text is the folder's own `LICENSE`.
- Changed here: everything that downloads or installs software or sends results to a server is removed (`lua/lua-install.sh`,
  the GitHub workflow, parts of `Makefile` and `perfutil.jl`); the `README.md` in the folder says what to install yourself.
- `randmtzig.c` inside it carries its own BSD-style notice (Copyright (C) 1997 - 2002, Makoto Matsumoto and Takuji
  Nishimura; Copyright (C) 2004, David Bateman), kept unchanged at the top of that file.
