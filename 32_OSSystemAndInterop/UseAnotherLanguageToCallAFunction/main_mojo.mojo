# Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not. It runs inside WSL, with stdin and stdout passed through.


def query(buffer_length: Int) -> String:
    var message = String("Here am I")
    if message.byte_length() <= buffer_length:
        return message
    return String("")


def main() raises:
    var line = String(input().strip())
    if line.byte_length() > 0:
        var reply = query(atol(line))
        if reply.byte_length() > 0:
            print(reply)
