# Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D75): verify feeds stdin.txt (the task page's three expressions, then an empty line); end of input also ends the loop (EOFError is caught).
from itertools import product

while True:
    try:
        bexp = input('\nBoolean expression: ')
    except EOFError:
        print("\nThank you")
        break
    bexp = bexp.strip()
    if not bexp:
        print("\nThank you")
        break
    code = compile(bexp, '<string>', 'eval')
    names = code.co_names
    print('\n' + ' '.join(names), ':', bexp)
    for values in product(range(2), repeat=len(names)):
        env = dict(zip(names, values))
        print(' '.join(str(v) for v in values), ':', eval(code, env))
