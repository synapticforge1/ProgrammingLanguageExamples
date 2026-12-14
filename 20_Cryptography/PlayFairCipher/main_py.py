# Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D18): the keyword, the Q option and the plain text are fixed (the task's example) instead of read from the terminal.
# /// script
# dependencies = [
#     "numpy>=2.4.1",
# ]
# ///
from enum import Enum
import numpy as np

class PlayfairOption(Enum):
    NO_Q = 1
    I_EQUALS_J = 2

class Playfair:
    def __init__(self, keyword: str, pfo: PlayfairOption):
        self.pfo = pfo
        self.table = np.empty((5, 5), dtype=str)

        # build table
        used = [False] * 26
        if pfo == PlayfairOption.NO_Q:
            used[16] = True  # Q used
        else:
            used[9] = True  # J used
        
        alphabet = keyword.upper() + "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        i, j = 0, 0
        for c in alphabet:
            if c < 'A' or c > 'Z':
                continue
            d = ord(c) - 65
            if not used[d]:
                self.table[i, j] = c
                used[d] = True
                j += 1
                if j == 5:
                    i += 1
                    if i == 5:
                        break  # table has been filled
                    j = 0

    def get_clean_text(self, plain_text: str) -> str:
        plain_text = plain_text.upper()
        clean_text = ""
        prev_char = '\0'
        for char in plain_text:
            if char < 'A' or char > 'Z' or (char == 'Q' and self.pfo == PlayfairOption.NO_Q):
                continue
            if char == 'J' and self.pfo == PlayfairOption.I_EQUALS_J:
                char = 'I'
            if char != prev_char:
                clean_text += char
            else:
                clean_text += "X" + char
            prev_char = char
        
        if len(clean_text) % 2 == 1:
            clean_text += 'X' if clean_text[-1] != 'X' else 'Z'
        
        return clean_text

    def find_char(self, c: str) -> tuple:
        for i in range(5):
            for j in range(5):
                if self.table[i, j] == c:
                    return (i, j)
        return (-1, -1)

    def encode(self, plain_text: str) -> str:
        clean_text = self.get_clean_text(plain_text)
        cipher_text = ""
        for i in range(0, len(clean_text), 2):
            row1, col1 = self.find_char(clean_text[i])
            row2, col2 = self.find_char(clean_text[i + 1])
            if row1 == row2:
                cipher_text += self.table[row1, (col1 + 1) % 5] + self.table[row2, (col2 + 1) % 5]
            elif col1 == col2:
                cipher_text += self.table[(row1 + 1) % 5, col1] + self.table[(row2 + 1) % 5, col2]
            else:
                cipher_text += self.table[row1, col2] + self.table[row2, col1]
            if i < len(clean_text) - 2:
                cipher_text += " "
        return cipher_text

    def decode(self, cipher_text: str) -> str:
        decoded_text = ""
        for i in range(0, len(cipher_text), 3):
            row1, col1 = self.find_char(cipher_text[i])
            row2, col2 = self.find_char(cipher_text[i + 1])
            if row1 == row2:
                decoded_text += self.table[row1, (col1 - 1) % 5] + self.table[row2, (col2 - 1) % 5]
            elif col1 == col2:
                decoded_text += self.table[(row1 - 1) % 5, col1] + self.table[(row2 - 1) % 5, col2]
            else:
                decoded_text += self.table[row1, col2] + self.table[row2, col1]
            if i < len(cipher_text) - 3:
                decoded_text += " "
        return decoded_text

    def print_table(self):
        print("The table to be used is :\n")
        for i in range(5):
            print(" ".join(self.table[i]))

def main():
    keyword = "Playfair example"
    ignore_q = "n"  # J = I
    pfo = PlayfairOption.NO_Q if ignore_q == 'y' else PlayfairOption.I_EQUALS_J
    playfair = Playfair(keyword, pfo)
    playfair.print_table()
    plain_text = "Hide the gold in...the TREESTUMP!!!"
    encoded_text = playfair.encode(plain_text)
    print(f"\nEncoded text is : {encoded_text}")
    decoded_text = playfair.decode(encoded_text)
    print(f"Decoded text is : {decoded_text}")

if __name__ == "__main__":
    main()

