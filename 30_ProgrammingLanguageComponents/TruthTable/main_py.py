# Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D75): verify feeds stdin.txt (the task page's three expressions, then an empty line); end of input also ends the loop (EOFError is caught).
# Changed (D99): the expression may hold only names, True, False, whole numbers, & | ^ ~, and, or, not and parentheses. It is checked before eval runs it, because eval runs any code in its text.
import ast
from itertools import product

ALLOWED = (ast.Expression, ast.BinOp, ast.BitAnd, ast.BitOr, ast.BitXor, ast.UnaryOp, ast.Invert, ast.Not,
           ast.BoolOp, ast.And, ast.Or, ast.Name, ast.Load)

def is_safe(tree):
    return all(isinstance(node, ALLOWED) or isinstance(node, ast.Constant) and isinstance(node.value, int)
               for node in ast.walk(tree))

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
    try:
        tree = ast.parse(bexp, mode='eval')
    except (SyntaxError, ValueError):
        tree = None
    if tree is None or not is_safe(tree):
        print('\nNot a boolean expression:', bexp)
        continue
    code = compile(tree, '<string>', 'eval')
    names = code.co_names
    print('\n' + ' '.join(names), ':', bexp)
    for values in product(range(2), repeat=len(names)):
        env = dict(zip(names, values))
        print(' '.join(str(v) for v in values), ':', eval(code, env))
