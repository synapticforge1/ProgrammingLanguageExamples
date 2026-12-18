# Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo 1.2 has real list comprehensions (pts1 is one, like Python). It has no generators (yield) and no
# generator expressions, so the lazy variants of the Python file are left out. Closures that capture variables
# cannot be passed as function arguments in 1.2.0 ("Could not infer capture convention"), so the list-monad
# versions pts2 and pts3 pass x, y and m as plain arguments to top-level functions instead of lambdas.
comptime Triple = Tuple[Int, Int, Int]


# pts1 :: Int -> [(Int, Int, Int)]
def pts1(n: Int) -> List[Triple]:
    var m = 1 + n
    return [
        (x, y, z)
        for x in range(1, m)
        for y in range(x, m)
        for z in range(y, m)
        if x**2 + y**2 == z**2
    ]


# The innermost step of the monad: a match is a one-item list, a non-match is the empty list.
def pick(x: Int, y: Int, z: Int) -> List[Triple]:
    if x**2 + y**2 == z**2:
        return [(x, y, z)]
    return []


# pts2: bindList by hand: for each element, bind the function result and concatenate.
def pts2(n: Int) -> List[Triple]:
    var m = 1 + n
    var out = List[Triple]()
    for x in range(1, m):
        for y in range(x, m):
            for z in range(y, m):
                out.extend(pick(x, y, z))
    return out^


# pts3: concatMap, one level per function, each flattening the lists of the level below.
def concat_z(x: Int, y: Int, m: Int) -> List[Triple]:
    var out = List[Triple]()
    for z in range(y, m):
        out.extend(pick(x, y, z))
    return out^


def concat_y(x: Int, m: Int) -> List[Triple]:
    var out = List[Triple]()
    for y in range(x, m):
        out.extend(concat_z(x, y, m))
    return out^


def pts3(n: Int) -> List[Triple]:
    var m = 1 + n
    var out = List[Triple]()
    for x in range(1, m):
        out.extend(concat_y(x, m))
    return out^


def show(label: String, ts: List[Triple]):
    var parts = List[String]()
    for t in ts:
        parts.append("({}, {}, {})".format(t[0], t[1], t[2]))
    print(label, "[" + ", ".join(parts) + "]")


def main() raises:
    show("Triples1:", pts1(20))
    show("Triples2:", pts2(20))
    show("Triples3:", pts3(20))
