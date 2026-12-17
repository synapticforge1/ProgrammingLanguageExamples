# Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


struct Square(Copyable, Movable):
    var cells: List[String]  # row-major, one character per cell
    var n: Int

    def __init__(out self, alphabet: String):
        self.cells = List[String]()
        for c in alphabet.codepoints():
            self.cells.append(String(c))
        var n = 1
        while n * n < len(self.cells):
            n += 1
        self.n = n

    def find(self, c: String) -> Int:
        for i in range(len(self.cells)):
            if self.cells[i] == c:
                return i
        return -1

    def show(self):
        # pprint style: tuple of tuples, one row per line
        for i in range(self.n):
            var line = String("((" if i == 0 else " (")
            for j in range(self.n):
                if j > 0:
                    line += ", "
                line += repr(self.cells[i * self.n + j])
            line += ")" if i < self.n - 1 else "))"
            if i < self.n - 1:
                line += ","
            print(line)


def encrypt(message: String, sq: Square) -> String:
    var rows = List[Int]()
    var cols = List[Int]()
    for c in message.codepoints():
        var k = sq.find(String(c))
        if k >= 0:
            rows.append(k // sq.n)
            cols.append(k % sq.n)
    var coords = rows.copy()
    coords.extend(cols^)
    var out = String()
    var i = 0
    while i + 1 < len(coords):
        out += sq.cells[coords[i] * sq.n + coords[i + 1]]
        i += 2
    return out


def decrypt(message: String, sq: Square) -> String:
    var coords = List[Int]()
    for c in message.codepoints():
        var k = sq.find(String(c))
        if k >= 0:
            coords.append(k // sq.n)
            coords.append(k % sq.n)
    var half = len(message.as_bytes())
    var out = String()
    for i in range(len(coords) // 2):
        out += sq.cells[coords[i] * sq.n + coords[half + i]]
    return out


def normalize(message: String) -> String:
    return message.upper().replace("J", "I")


def main() raises:
    var typical = Square("ABCDEFGHIKLMNOPQRSTUVWXYZ")
    var example = Square("BGWKZQPNDSIOAXEFCLUMTHYVR")
    var messages: List[String] = [
        "ATTACKATDAWN",
        "FLEEATONCE",
        "FLEEATONCE",
        normalize("The invasion will start on the first of January"),
        String("The invasion will start on the first of January").upper(),
    ]
    var squares: List[Square] = [
        typical.copy(),
        example.copy(),
        typical.copy(),
        Square("PLAYFIREXMBCDGHKNOQSTUVWZ"),
        Square("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"),
    ]
    for t in range(len(messages)):
        squares[t].show()
        print("Message  :", messages[t])
        var enc = encrypt(messages[t], squares[t])
        print("Encrypted:", enc)
        print("Decrypted:", decrypt(enc, squares[t]))
        print("")
