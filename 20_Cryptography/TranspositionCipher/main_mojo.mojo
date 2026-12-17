# Original example from this collection (not a Rosetta Code task): TranspositionCipher
# Transliterated from main_py.py.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def encrypt_transposition(key: Int, message: String) -> String:
    var chars = List[String]()
    for c in message.codepoints():
        var s = String(c)
        if s != " ":
            chars.append(s)
    var columns = key
    var rows = (len(chars) + columns - 1) // columns
    while len(chars) < rows * columns:
        chars.append("X")
    var ciphertext = String()
    for col in range(columns):
        for row in range(rows):
            ciphertext += chars[col + row * columns]
    return ciphertext


def decrypt_transposition(key: Int, ciphertext: String) -> String:
    var chars = List[String]()
    for c in ciphertext.codepoints():
        chars.append(String(c))
    var columns = key
    var rows = (len(chars) + columns - 1) // columns
    var grid = List[String]()
    for _ in range(len(chars)):
        grid.append("")
    var char_idx = 0
    for col in range(columns):
        for row in range(rows):
            var index = col + row * columns
            if char_idx < len(chars):
                grid[index] = chars[char_idx]
                char_idx += 1
    return "".join(grid)


def main() raises:
    var key = 4
    var original = "MEETMEATTHEPARK"
    var encrypted = encrypt_transposition(key, original)
    var decrypted = decrypt_transposition(key, encrypted)
    print("Key:      ", key)
    print("Original: ", original)
    print("Encrypted:", encrypted)
    print("Decrypted:", decrypted)
