# Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D5): added the Rosetta Code Python optim4 dynamic programme and its printing (Dims, Order, Cost for the task's three lists), so the program solves the task and not only the parenthesization listing.
def parens(n):
    def aux(n, k):
        if n == 1:
            yield k
        elif n == 2:
            yield [k, k + 1]
        else:
            a = []
            for i in range(1, n):
                for u in aux(i, k):
                    for v in aux(n - i, k + i):
                        yield [u, v]
    yield from aux(n, 0)

def optim4(a):
    global u
    n = len(a) - 1
    u = [None] * n
    u[0] = [[None, 0]] * n
    for j in range(1, n):
        v = [None] * (n - j)
        for i in range(n - j):
            m = None
            for k in range(j):
                s1, c1 = u[k][i]
                s2, c2 = u[j - k - 1][i + k + 1]
                c = c1 + c2 + a[i] * a[i + k + 1] * a[i + j + 1]
                if m is None or c < m:
                    s = k
                    m = c
            v[i] = [s, m]
        u[j] = v
    def aux(i, j):
        s, c = u[j][i]
        if s is None:
            return i
        else:
            return [aux(i, s), aux(i + s + 1, j - s - 1)]
    return u[n - 1][0][1], aux(0, n - 1)

def letters(t):
    if isinstance(t, int):
        return chr(65 + t)
    return "(" + letters(t[0]) + letters(t[1]) + ")"

if __name__=="__main__":
    for u in parens(4):
        print(u)
    print()
    for a in ([5, 6, 3, 1], [1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2],
              [1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10]):
        cost, order = optim4(a)
        print("Dims  :", a)
        print("Order :", letters(order))
        print("Cost  :", cost)
        print()
