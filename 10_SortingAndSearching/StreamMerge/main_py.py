# Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import heapq
import io
import sys

# Three sorted input streams. With file names on the command line they are read from
# those files; otherwise small in-memory text streams stand in for them.
if sys.argv[1:]:
    sources = [open(source) for source in sys.argv[1:]]
else:
    sources = [
        io.StringIO("ant\ncat\nemu\nhen\n"),
        io.StringIO("bee\ncat\ndog\nhen\nowl\n"),
        io.StringIO("ape\nbat\ndog\nfox\nyak\n"),
    ]

def lines(source):
    for line in source:
        yield line.rstrip("\n")

# heapq.merge is lazy: it only holds one buffered item per stream
for item in heapq.merge(*(lines(source) for source in sources)):
    print(item)
