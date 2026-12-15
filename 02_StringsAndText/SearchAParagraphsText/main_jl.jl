# Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const filename = "rsc/Traceback.txt"
const pmarker, target = "Traceback (most recent call last):", "SystemError"

foreach(
    p -> println(p, p[end] == '\n' ? "" : "\n", "-"^16),
    [
        p[findfirst(pmarker, p).start:end] for
        p in split(read(filename, String), r"\r?\n\r?\n") if
        contains(p, pmarker) && contains(p, target)
    ],
)
