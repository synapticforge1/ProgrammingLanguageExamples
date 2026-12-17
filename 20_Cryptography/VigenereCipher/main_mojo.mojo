# Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def encrypt(message: String, key: String) -> String:
    """Vigenere encryption of message using key."""
    # Converted to uppercase; non-alpha characters stripped out.
    var letters = List[UInt8]()
    for b in message.upper().as_bytes():
        if b >= 65 and b <= 90:
            letters.append(b)
    var kb = key.as_bytes()
    var out = List[UInt8]()
    for i in range(len(letters)):
        var k = Int(kb[i % len(kb)])
        out.append(UInt8((k + Int(letters[i]) - 130) % 26 + 65))
    return String(unsafe_from_utf8=out)


def decrypt(message: String, key: String) -> String:
    """Vigenere decryption of message using key."""
    var mb = message.as_bytes()
    var kb = key.as_bytes()
    var out = List[UInt8]()
    for i in range(len(mb)):
        var k = Int(kb[i % len(kb)])
        out.append(UInt8((Int(mb[i]) - k - 130) % 26 + 65))
    return String(unsafe_from_utf8=out)


def main() raises:
    var text = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!"
    var key = "VIGENERECIPHER"

    var encr = encrypt(text, key)
    var decr = decrypt(encr, key)

    print(text)
    print("Encrypted:", encr)
    print("Decrypted:", decr)
