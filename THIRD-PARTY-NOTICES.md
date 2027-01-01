# Third-party notices

This repository is distributed under the GNU Free Documentation License 1.3 (`LICENSE`), as its examples come
from Rosetta Code (see `ATTRIBUTION.md`); the tooling in `scripts/` is under the MIT License (`scripts/LICENSE`).
The material below comes from other projects and keeps its own licence. Data files copied from elsewhere are
described in a `PROVENANCE.md` beside them.

No compiled binaries are committed: examples are built outside the repository by `scripts/verify.ts`.

## Julia Microbenchmarks

- Where: `33_ConcurrencyAndPerformance/SpeedTest/Microbenchmarks-master/`
- Source: <https://github.com/JuliaLang/Microbenchmarks>, an older snapshot of its `master` branch (the flat layout,
  before the per-language folders); the commit was not recorded.
- Licence: MIT, Copyright (c) 2009-2018 Jeff Bezanson, Stefan Karpinski, Viral B. Shah, and other contributors.
  The full text is the folder's own `LICENSE`.
- `randmtzig.c` inside it carries its own BSD-style notice (Copyright (C) 1997 - 2002, Makoto Matsumoto and Takuji
  Nishimura; Copyright (C) 2004, David Bateman), kept unchanged at the top of that file.

## The Computer Language Benchmarks Game

- Where: `33_ConcurrencyAndPerformance/SpeedTest/SpeedTest_pidigits/` (`pidigits.jl`, `pidigits.js`, `pidigits.ts`);
  each file names its contributors in its opening comment.
- Source: <https://salsa.debian.org/benchmarksgame-team/benchmarksgame/>
- Licence: the Revised BSD license, as published at
  <https://benchmarksgame-team.pages.debian.net/benchmarksgame/license.html>:

```
Copyright © 2004-2008 Brent Fulgham, 2005-2025 Isaac Gouy
All rights reserved.

Redistribution and use in source and binary forms, with or without modification, are permitted provided that the
following conditions are met:

Redistributions of source code must retain the above copyright notice, this list of conditions and the following
disclaimer.

Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following
disclaimer in the documentation and/or other materials provided with the distribution.

Neither the name "The Computer Language Benchmarks Game" nor the name "The Benchmarks Game" nor the name "The
Computer Language Shootout Benchmarks" nor the names of its contributors may be used to endorse or promote products
derived from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES,
INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY,
WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

## Generated code

- `33_ConcurrencyAndPerformance/SpeedTest/SpeedTest_moment/Moment_c.zig` is the output of `zig translate-c` on
  the old `moment_c.c` (now `01_Mathematics/General/BeamMoment/main_c.c`), translated against the macOS SDK headers (Apple's libc, BSD-derived). Besides
  the program it holds extern declarations, constants and one-line macro helpers from those headers (such as
  `__sputc` from `stdio.h`); no compiled library code.
