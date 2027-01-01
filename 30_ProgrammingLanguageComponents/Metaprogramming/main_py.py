# Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
# Adapted from the Rosetta Code Python solution (GFDL 1.3), updated because MacroPy is not available. See ATTRIBUTION.md.
# The RC solution is a MacroPy macro: expand[1 + 2] becomes lambda x: x * (1 + 2) + 10. The standard library's
# ast module does the same rewrite: the function below takes the syntax tree of an expression and returns code.
import ast


def expand(source):
    tree = ast.parse(source, mode="eval").body
    addition = 10
    # q[lambda x: x * ast[tree] + u[addition]]
    lam = ast.Expression(ast.Lambda(
        args=ast.arguments(posonlyargs=[], args=[ast.arg("x")], kwonlyargs=[], kw_defaults=[], defaults=[]),
        body=ast.BinOp(ast.BinOp(ast.Name("x", ast.Load()), ast.Mult(), tree), ast.Add(), ast.Constant(addition))))
    ast.fix_missing_locations(lam)
    print(ast.unparse(lam))
    # Warning (security): eval runs any code in its text. Never give it text from outside, such as typed input, a file or a web page.
    return eval(compile(lam, "<expand>", "eval"))


func = expand("1 + 2")
print(func(5))


# Decorators and metaclasses are the conventional Python facilities: a decorator rewrites a function at definition time.
def traced(f):
    def wrapper(*a):
        r = f(*a)
        print(f"{f.__name__}{a} -> {r}")
        return r
    return wrapper


@traced
def add(a, b):
    return a + b


add(2, 3)
