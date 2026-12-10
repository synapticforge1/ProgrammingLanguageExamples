# Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
'''Ordered Partitions'''

from typing import List, Tuple

def partitions(xs: List[int]) -> List[List[List[int]]]:
    '''Ordered partitions of xs.'''
    n = sum(xs)

    def go(s: List[int], n: int, ys: List[int]) -> List[List[List[int]]]:
        if not ys:
            return [[]]
        return [
            [l] + r
            for (l, rest) in choose(s)(n)(ys[0])
            for r in go(rest, n - ys[0], ys[1:])
        ]
    return go(list(range(1, n+1)), n, xs)

def choose(xs: List[int]) -> callable:
    '''(m items chosen from n items, the rest)'''
    def go(xs: List[int], n: int, m: int) -> List[Tuple[List[int], List[int]]]:
        if m == 0:
            return [([], xs)]
        if n == m:
            return [(xs, [])]
        f = lambda x: [xs[0]] + x
        choice = choose(xs[1:])(n - 1)
        return [([xs[0]] + x, y) for x, y in choice(m - 1)] + \
               [(x, [xs[0]] + y) for x, y in choice(m)]
    return lambda n: lambda m: go(xs, n, m)

# TEST ----------------------------------------------------
def main():
    '''Tests of the partitions function'''

    f = partitions
    print(
        fTable(main.__doc__ + ':')(
            lambda x: '\n' + f.__name__ + '(' + repr(x) + ')'
        )(
            lambda ps: '\n\n' + '\n'.join(
                '    ' + repr(p) for p in ps
            )
        )(f)([
            [2, 0, 2],
            [1, 1, 1]
        ])
    )

# DISPLAY -------------------------------------------------

def fTable(s: str) -> callable:
    '''Heading -> x display function -> fx display function ->
                     f -> xs -> tabular string.
    '''
    def go(xShow, fxShow, f, xs):
        ys = [xShow(x) for x in xs]
        w = max(map(len, ys))
        return s + '\n' + '\n'.join(map(
            lambda x, y: y.rjust(w, ' ') + ' -> ' + fxShow(f(x)),
            xs, ys
        ))
    return lambda xShow: lambda fxShow: lambda f: lambda xs: go(
        xShow, fxShow, f, xs
    )

# MAIN ---
if __name__ == '__main__':
    main()

