# Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed (D18): the keyword, the Q option and the plain text are fixed (the task's example) instead of read from the terminal.
# The table is a flat List[Int] of letter codes (no numpy); letters are handled as byte values.

comptime NO_Q = 1
comptime I_EQUALS_J = 2


struct Playfair(Copyable, Movable):
    var pfo: Int
    var table: List[Int]

    def __init__(out self, keyword: String, pfo: Int):
        self.pfo = pfo
        self.table = List[Int]()
        var used = List[Bool]()
        for _ in range(26):
            used.append(False)
        if pfo == NO_Q:
            used[16] = True  # Q used
        else:
            used[9] = True  # J used
        var alphabet = keyword.upper() + "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        for b in alphabet.as_bytes():
            var c = Int(b)
            if c < 65 or c > 90:
                continue
            var d = c - 65
            if not used[d]:
                self.table.append(c)
                used[d] = True
                if len(self.table) == 25:
                    break  # table has been filled

    def get_clean_text(self, plain_text: String) -> List[Int]:
        var clean = List[Int]()
        var prev = 0
        for b in plain_text.upper().as_bytes():
            var c = Int(b)
            if c < 65 or c > 90 or (c == 81 and self.pfo == NO_Q):
                continue
            if c == 74 and self.pfo == I_EQUALS_J:
                c = 73
            if c != prev:
                clean.append(c)
            else:
                clean.append(88)  # X
                clean.append(c)
            prev = c
        if len(clean) % 2 == 1:
            clean.append(88 if clean[len(clean) - 1] != 88 else 90)
        return clean^

    def find_pos(self, c: Int) -> Int:
        for i in range(25):
            if self.table[i] == c:
                return i
        return -1

    def shift_pair(self, a: Int, b: Int, step: Int) -> String:
        var p1 = self.find_pos(a)
        var p2 = self.find_pos(b)
        var row1 = p1 // 5
        var col1 = p1 % 5
        var row2 = p2 // 5
        var col2 = p2 % 5
        var r = String()
        if row1 == row2:
            r += chr(self.table[row1 * 5 + (col1 + step) % 5])
            r += chr(self.table[row2 * 5 + (col2 + step) % 5])
        elif col1 == col2:
            r += chr(self.table[((row1 + step) % 5) * 5 + col1])
            r += chr(self.table[((row2 + step) % 5) * 5 + col2])
        else:
            r += chr(self.table[row1 * 5 + col2])
            r += chr(self.table[row2 * 5 + col1])
        return r^

    def encode(self, plain_text: String) -> String:
        var clean = self.get_clean_text(plain_text)
        var cipher = String()
        for i in range(0, len(clean), 2):
            cipher += self.shift_pair(clean[i], clean[i + 1], 1)
            if i < len(clean) - 2:
                cipher += " "
        return cipher^

    def decode(self, cipher_text: String) -> String:
        var bytes = cipher_text.as_bytes()
        var n = len(bytes)
        var decoded = String()
        for i in range(0, n, 3):
            decoded += self.shift_pair(Int(bytes[i]), Int(bytes[i + 1]), 4)
            if i < n - 3:
                decoded += " "
        return decoded^

    def print_table(self):
        print("The table to be used is :\n")
        for i in range(5):
            var line = String()
            for j in range(5):
                if j > 0:
                    line += " "
                line += chr(self.table[i * 5 + j])
            print(line)


def main():
    var keyword = "Playfair example"
    var ignore_q = "n"  # J = I
    var pfo = NO_Q if ignore_q == "y" else I_EQUALS_J
    var playfair = Playfair(keyword, pfo)
    playfair.print_table()
    var plain_text = "Hide the gold in...the TREESTUMP!!!"
    var encoded_text = playfair.encode(plain_text)
    print("\nEncoded text is : " + encoded_text)
    var decoded_text = playfair.decode(encoded_text)
    print("Decoded text is : " + decoded_text)
