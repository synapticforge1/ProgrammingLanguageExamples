import re

def error(message):
    print(f"false  {startpos}\n{' ' * (pos - startpos + 7)}^ {message}")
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

tests = [
    "3 + not 5",
    "3 + (not 5)",
    "(42 + 3",
    "(42 + 3 some_other_syntax_error",
    "not 3 < 4 or (true or 3/4+8*5-5*2 < 56) and 4*3 < 12 or not true",
    "and 3 < 2",
    "not 7 < 2",
    "2 < 3 < 4",
    "2 < foobar - 3 < 4",
    "2 < foobar and 3 < 4",
    "4 * (32 - 16) + 9 = 73",
    "235 76 + 1",
    "a + b = not c and false",
    "a + b = (not c) and false",
    "a + b = (not c and false)",
    "ab_c / bd2 or < e_f7",
    "g not = h",
    "i++",
    "j & k",
    "l or _m",
    "wombat",
    "WOMBAT or monotreme",
    "a + b - c * d / e < f and not ( g = h )",
    "$",
]

def main():
    for test in tests:
        parse(test)

if __name__ == "__main__":
    main()

