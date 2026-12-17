# Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no heapq.merge, so the lazy k-way merge is written by hand: one cursor per stream,
# repeatedly emit the smallest head line (ties go to the earlier stream, as heapq.merge does).
from std.sys import argv


def split_lines(text: String) -> List[String]:
    var out: List[String] = []
    for p in text.split("\n"):
        out.append(String(p))
    if len(out) > 0 and out[len(out) - 1].byte_length() == 0:
        _ = out.pop()
    return out^


def main() raises:
    # Three sorted input streams: files named on the command line, else small in-memory ones.
    var sources: List[List[String]] = []
    var args = argv()
    if len(args) > 1:
        for i in range(1, len(args)):
            with open(String(args[i]), "r") as f:
                sources.append(split_lines(f.read()))
    else:
        sources.append(split_lines("ant\ncat\nemu\nhen\n"))
        sources.append(split_lines("bee\ncat\ndog\nhen\nowl\n"))
        sources.append(split_lines("ape\nbat\ndog\nfox\nyak\n"))

    var pos: List[Int] = []
    for _ in range(len(sources)):
        pos.append(0)

    while True:
        var best = -1
        for s in range(len(sources)):
            if pos[s] < len(sources[s]):
                if best < 0 or sources[s][pos[s]] < sources[best][pos[best]]:
                    best = s
        if best < 0:
            break
        print(sources[best][pos[best]])
        pos[best] += 1
