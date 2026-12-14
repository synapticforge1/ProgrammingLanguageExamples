# Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Importing the required library
from collections import defaultdict

# Dictionary for Bacon's cipher codes
codes = {
    'a': "AAAAA", 'b': "AAAAB", 'c': "AAABA", 'd': "AAABB", 'e': "AABAA",
    'f': "AABAB", 'g': "AABBA", 'h': "AABBB", 'i': "ABAAA", 'j': "ABAAB",
    'k': "ABABA", 'l': "ABABB", 'm': "ABBAA", 'n': "ABBAB", 'o': "ABBBA",
    'p': "ABBBB", 'q': "BAAAA", 'r': "BAAAB", 's': "BAABA", 't': "BAABB",
    'u': "BABAA", 'v': "BABAB", 'w': "BABBA", 'x': "BABBB", 'y': "BBAAA",
    'z': "BBAAB", ' ': "BBBAA",  # use ' ' to denote any non-letter
}

# Function to encode the plain text
def encode(plain_text, message):
    pt = plain_text.lower()
    encoded_text = []
    for c in pt:
        if 'a' <= c <= 'z':
            encoded_text.append(codes[c])
        else:
            encoded_text.append(codes[' '])
    et = ''.join(encoded_text)
    mg = message.lower()  # 'A's to be in lower case, 'B's in upper case
    encoded_message = []
    count = 0
    for c in mg:
        if 'a' <= c <= 'z':
            if et[count] == 'A':
                encoded_message.append(c)
            else:
                encoded_message.append(c.upper())  # upper case equivalent
            count += 1
            if count == len(et):
                break
        else:
            encoded_message.append(c)
    return ''.join(encoded_message)

# Function to decode the message
def decode(message):
    decoded_text = []
    for c in message:
        if 'a' <= c <= 'z':
            decoded_text.append('A')
        elif 'A' <= c <= 'Z':
            decoded_text.append('B')
    et = ''.join(decoded_text)
    decoded_message = []
    reverse_codes = {v: k for k, v in codes.items()}
    for i in range(0, len(et), 5):
        quintet = et[i:i+5]
        key = reverse_codes[quintet]
        decoded_message.append(key)
    return ''.join(decoded_message)

# Main function to run the encode and decode
if __name__ == "__main__":
    plain_text = "the quick brown fox jumps over the lazy dog"
    message = ("bacon's cipher is a method of steganography created by francis bacon. "
               "this task is to implement a program for encryption and decryption of "
               "plaintext using the simple alphabet of the baconian cipher or some "
               "other kind of representation of this alphabet (make anything signify anything). "
               "the baconian alphabet may optionally be extended to encode all lower "
               "case characters individually and/or adding a few punctuation characters "
               "such as the space.")
    cipher_text = encode(plain_text, message)
    print("Cipher text ->\n{}".format(cipher_text))
    decoded_text = decode(cipher_text)
    print("\nHidden text ->\n{}".format(decoded_text))