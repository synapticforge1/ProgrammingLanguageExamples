# Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D59): reads rsc/input.txt when no file is given (the tests moved from the program to rsc/input.txt).
# Changed: error() computed pos - startpos on strings (TypeError); the caret column is now len(startpos) - len(pos).
import re
import sys

def error(message):
    print(f"false  {startpos}\n{' ' * (len(startpos) - len(pos) + 7)}^ {message}")
    raise ValueError(message)

def expr(level):
    global pos
    pos = pos.lstrip()  # skip white space
    
    if pos.startswith('('):
        pos = pos[1:]
        expr(0)
        if not pos.startswith(')'):
            error("missing close paren")
        pos = pos[1:]
    elif level <= 4 and pos.startswith('not '):
        pos = pos[4:]
        expr(6)
    elif re.match(r'(or|and|not)\b', pos):
        error("expected a primary, found an operator")
    elif pos[0].isdigit():
        pos = pos[re.match(r'\d+', pos).end():]
    elif pos[0].isalpha():
        pos = pos[re.match(r'[a-zA-Z0-9_]+', pos).end():]
    else:
        error("expected a primary")

    while True:
        pos = pos.lstrip()
        if level <= 2 and pos.startswith('or '):
            pos = pos[3:]
            expr(3)
        elif level <= 3 and pos.startswith('and '):
            pos = pos[4:]
            expr(4)
        elif level <= 4 and (pos.startswith('=') or pos.startswith('<')):
            pos = pos[1:]
            expr(5)
        elif level == 5 and (pos.startswith('=') or pos.startswith('<')):
            error("non-associative")
        elif level <= 6 and (pos.startswith('+') or pos.startswith('-')):
            pos = pos[1:]
            expr(7)
        elif level <= 7 and (pos.startswith('*') or pos.startswith('/')):
            pos = pos[1:]
            expr(8)
        else:
            break
    return True

def parse(source):
    global pos, startpos
    startpos = pos = source
    try:
        expr(0)
        if pos:
            error("unexpected character following valid parse")
        print(f" true  {source}")
    except ValueError:
        pass

def main():
    path = sys.argv[1] if len(sys.argv) > 1 else "rsc/input.txt"
    with open(path, encoding="utf-8") as f:
        for line in f:
            line = line.rstrip("\r\n")
            if line:
                parse(line)

if __name__ == "__main__":
    main()
