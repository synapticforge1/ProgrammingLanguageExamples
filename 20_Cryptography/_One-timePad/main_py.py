import os
import random

CHARS_PER_LINE = 48
CHUNK_SIZE = 6
COLS = 8
DEMO = True  # would normally be set to False

class FileType:
    OTP = "OTP"
    ENC = "ENC"
    DEC = "DEC"

def is_alpha(c):
    return 'A' <= c <= 'Z'

def to_alpha(s):
    return ''.join(filter(is_alpha, s))

def is_otp_related(filename):
    return filename.endswith(".1tp") or filename.endswith(".1tp_cpy") or \
           filename.endswith(".1tp_enc") or filename.endswith(".1tp_dec")

def make_pad(n_lines):
    n_chars = n_lines * CHARS_PER_LINE
    return ''.join(chr(random.randint(65, 90)) for _ in range(n_chars)).in_chunks(n_lines, FileType.OTP)

def vigenere(text, key, encrypt=True):
    sb = []
    for i, c in enumerate(text):
        ci = (ord(c) + ord(key[i]) - 130) % 26 if encrypt else (ord(c) - ord(key[i]) + 26) % 26
        sb.append(chr(ci + 65))
    temp = len(sb) % CHARS_PER_LINE
    if temp > 0:  # pad with random characters so each line is a full one
        sb.extend(chr(random.randint(65, 90)) for _ in range(temp, CHARS_PER_LINE))
    ft = FileType.ENC if encrypt else FileType.DEC
    return ''.join(sb).in_chunks(len(sb) // CHARS_PER_LINE, ft)

def in_chunks(s, n_lines, ft):
    chunks = [s[i:i + CHUNK_SIZE] for i in range(0, len(s), CHUNK_SIZE)]
    sb = []
    for i in range(n_lines):
        j = i * COLS
        sb.append(" " + " ".join(chunks[j:j + COLS]))
    s = " file\n" + ''.join(sb)
    if ft == FileType.OTP:
        return "# OTP" + s
    elif ft == FileType.ENC:
        return "# Encrypted" + s
    else:
        return "# Decrypted" + s

def menu():
    print("""
        |
        |1. Create one time pad file.
        |
        |2. Delete one time pad file.
        |
        |3. List one time pad files.
        |
        |4. Encrypt plain text.
        |
        |5. Decrypt cipher text.
        |
        |6. Quit program.
        |
    """)
    choice = None
    while choice is None or choice not in range(1, 7):
        choice = input("Your choice (1 to 6) : ")
        try:
            choice = int(choice)
        except ValueError:
            choice = None
    return choice

def main():
    while True:
        choice = menu()
        print()
        if choice == 1:  # Create OTP
            print("Note that encrypted lines always contain 48 characters.\n")
            file_name = input("OTP file name to create (without extension) : ") + ".1tp"
            n_lines = None

            while n_lines is None or n_lines not in range(1, 1001):
                n_lines = input("Number of lines in OTP (max 1000) : ")
                try:
                    n_lines = int(n_lines)
                except ValueError:
                    n_lines = None

            key = make_pad(n_lines)
            with open(file_name, 'w') as f:
                f.write(key)
            print(f"\n'{file_name}' has been created in the current directory.")
            if DEMO:
                file_name2 = file_name + "_cpy"  # copy for decryption
                with open(file_name2, 'w') as f:
                    f.write(key)
                print(f"'{file_name2}' has been created in the current directory.")
                print("\nThe contents of these files are :\n")
                print(key)

        elif choice == 2:  # Delete OTP
            print("Note that this will also delete ALL associated files.\n")
            to_delete1 = input("OTP file name to delete (without extension) : ") + ".1tp"
            to_delete2 = to_delete1 + "_cpy"
            to_delete3 = to_delete1 + "_enc"
            to_delete4 = to_delete1 + "_dec"
            all_to_delete = [to_delete1, to_delete2, to_delete3, to_delete4]
            deleted = 0
            print()
            for name in all_to_delete:
                if os.path.exists(name):
                    os.remove(name)
                    deleted += 1
                    print(f"'{name}' has been deleted from the current directory.")
            if deleted == 0:
                print("There are no files to delete.")

        elif choice == 3:  # List OTPs
            print("The OTP (and related) files in the current directory are:\n")
            otp_files = [f for f in os.listdir('.') if os.path.isfile(f) and is_otp_related(f)]
            otp_files.sort()
            print("\n".join(otp_files))

        elif choice == 4:  # Encrypt
            key_file = input("OTP file name to use (without extension) : ") + ".1tp"
            if os.path.exists(key_file):
                with open(key_file, 'r') as f:
                    lines = f.readlines()
                first = len(lines)
                for i in range(len(lines)):
                    if lines[i].startswith(" "):
                        first = i
                        break
                if first == len(lines):
                    print("\nThat file has no unused lines.")
                    continue
                lines2 = lines[first:]  # get rid of comments and used lines

                print("Text to encrypt :-\n")
                text = to_alpha(input().upper())
                len_text = len(text)
                n_lines = len_text // CHARS_PER_LINE
                if len_text % CHARS_PER_LINE > 0:
                    n_lines += 1

                if len(lines2) >= n_lines:
                    key = ''.join(lines2[i].strip() for i in range(n_lines)).to_alpha()
                    encrypted = vigenere(text, key)
                    enc_file = key_file + "_enc"
                    with open(enc_file, 'w') as f:
                        f.write(encrypted)
                    print(f"\n'{enc_file}' has been created in the current directory.")
                    for i in range(first, first + n_lines):
                        lines[i] = "-" + lines[i][1:]
                    with open(key_file, 'w') as f:
                        f.writelines(lines)
                    if DEMO:
                        print("\nThe contents of the encrypted file are :\n")
                        print(encrypted)
                else:
                    print("Not enough lines left in that file to do encryption")
            else:
                print("\nThat file does not exist.")

        elif choice == 5:  # Decrypt
            key_file = input("OTP file name to use (without extension) : ") + ".1tp_cpy"
            if os.path.exists(key_file):
                with open(key_file, 'r') as f:
                    key_lines = f.readlines()
                first = len(key_lines)
                for i in range(len(key_lines)):
                    if key_lines[i].startswith(" "):
                        first = i
                        break
                if first == len(key_lines):
                    print("\nThat file has no unused lines.")
                    continue
                key_lines2 = key_lines[first:]  # get rid of comments and used lines

                enc_file = key_file[:-8] + "enc"
                if os.path.exists(enc_file):
                    with open(enc_file, 'r') as f:
                        enc_lines = f.readlines()[1:]  # exclude comment line
                    n_lines = len(enc_lines)
                    if len(key_lines2) >= n_lines:
                        encrypted = ''.join(to_alpha(line.strip()) for line in enc_lines)
                        key = ''.join(key_lines2[i].strip() for i in range(n_lines)).to_alpha()
                        decrypted = vigenere(encrypted, key, False)
                        dec_file = key_file[:-8] + "dec"
                        with open(dec_file, 'w') as f:
                            f.write(decrypted)
                        print(f"\n'{dec_file}' has been created in the current directory.")
                        for i in range(first, first + n_lines):
                            key_lines[i] = "-" + key_lines[i][1:]
                        with open(key_file, 'w') as f:
                            f.writelines(key_lines)
                        if DEMO:
                            print("\nThe contents of the decrypted file are :\n")
                            print(decrypted)
                    else:
                        print("Not enough lines left in that file to do decryption")
                else:
                    print(f"\n'{enc_file}' is missing.")
            else:
                print("\nThat file does not exist.")

        else:
            return  # Quit

if __name__ == "__main__":
    main()

