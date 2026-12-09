# progress.md — categories finished in all 18 languages

Each line: the category, its folder count, the date it was verified, and notes. Closed items keep their IDs.

- `10_SortingAndSearching`: 44 folders, verified 2026-12-08 (the pilot, D7). All 18 languages pass in every folder.
- `40_NetworkingAndWeb`: 3 folders, verified 2026-12-08, re-verified from this repository 2026-12-09.
  - URL-parser: the 14 RC test URLs, split by RFC 3986; user files keep their URL libraries.
  - _WebScraping: timeanddate.com UTC page, saved copy `utc_page.html`; WASM and Vala read only the saved page.
  - YahooSearchInterface: parses only the sample pages `yahoo_results_p1.html` and `_p2.html` (D8).
  - Written from the task description (D9), except main_c (_WebScraping) and main_py (Yahoo) from old RC copies.
- `07_SoftwareLicensing`: 1 folder, verified 2026-12-09 (W1). All 18 languages pass.
  - TextProcessing_MaxLicensesInUse: the RC log `mlijobs.txt` (99 licences at two times). RC code for c, cpp, go,
    kt, java, jl and js (js rewritten from Windows Script Host to Bun file reading); the other eight transliterate
    main_py. main_rs fix: `cwd.join("/rsc/...")` opened the drive root; now `rsc/...`. The data is in the folder
    twice (`mlijobs.txt` for RC code, `rsc/mlijobs.txt` for the user files); the copies are identical.
