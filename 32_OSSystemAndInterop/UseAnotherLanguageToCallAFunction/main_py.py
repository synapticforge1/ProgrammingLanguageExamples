# Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to run as the Query process. See ATTRIBUTION.md.
# Changed (D37): the file was empty; it is now the Query process of the host-based task.
# D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
import sys


def query(buffer_length):
    message = b'Here am I'
    L = len(message)
    return message[0:L*(L <= buffer_length)]


line = sys.stdin.readline().strip()
if line:
    sys.stdout.buffer.write(query(int(line)) + b'\n')
    sys.stdout.buffer.flush()
