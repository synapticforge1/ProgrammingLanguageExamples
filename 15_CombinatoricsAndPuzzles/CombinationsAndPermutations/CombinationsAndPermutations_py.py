import math

def perm(n, k):
    return math.perm(int(n), int(k))

def comb(n, k):
    return math.comb(int(n), int(k))

P = 12.0
C = 60.0
j = 1.0
k = 10.0

while j < P:
    print(f"P({P},{j}) = {perm(P, j)}")
    j += 1.0

while k < C:
    print(f"C({C},{k}) = {comb(C, k)}")
    k += 10.0