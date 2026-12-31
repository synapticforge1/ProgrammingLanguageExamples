# Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo 1.2 has no generators, so the Python reader generator (yield lines, then receive the count with
# send()) becomes a struct that keeps its state: first it hands out the next line, then it receives the count.
# The two units alternate synchronously exactly as in the Python, so no threads are needed.


struct Reader(Movable):
    var lines: List[String]
    var pos: Int
    var count: Int

    def __init__(out self, path: String) raises:
        self.lines = []
        self.pos = 0
        self.count = -1
        with open(path, "r") as f:
            var text = f.read()
            var parts = text.split("\n")
            var n = len(parts)
            # a final newline does not start another line
            if n > 0 and parts[n - 1].byte_length() == 0:
                n -= 1
            for i in range(n):
                self.lines.append(String(parts[i].rstrip()))

    # first phase: the generator's "yield line"; None when the lines are used up
    def next_line(mut self) -> Optional[String]:
        if self.pos < len(self.lines):
            var line = self.lines[self.pos]
            self.pos += 1
            return line
        return None

    # second phase: the generator's "count = yield None", then the print
    def send(mut self, count: Int) raises:
        self.count = count
        print(t"Printed {self.count} lines.")


def main() raises:
    var r = Reader("rsc/input.txt")

    # printer
    var count = 0
    while True:
        var line = r.next_line()
        if line is None:
            break
        print(line.value())
        count += 1
    r.send(count)
