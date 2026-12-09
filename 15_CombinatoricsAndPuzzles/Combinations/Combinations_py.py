def comb(m, lst):
    if m == 0: return [[]]
    return [[x] + suffix for i, x in enumerate(lst)
            for suffix in comb(m - 1, lst[i + 1:])]

print(comb(3, range(5)))
from itertools import combinations

class Combo:
    def __init__(self, chunk_len, data):
        self.chunk_len = chunk_len
        self.data = data

    def __iter__(self):
        return combinations(self.data, self.chunk_len)

def main():
    v1 = [1, 2, 3, 4, 5]
    combo = Combo(3, v1)
    for c in combo:
        print(c)
    
    v2 = ["A", "B", "C", "D", "E"]
    combo = Combo(3, v2)
    for c in combo:
        print(c)

if __name__ == "__main__":
    main()


