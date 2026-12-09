import itertools

def cartesian_product(lists):
    res = [[]]
    for l in lists:
        tmp = []
        for r in res:
            for el in l:
                tmp_el = r.copy()
                tmp_el.append(el)
                tmp.append(tmp_el)
        res = tmp
    return res

if __name__ == "__main__":
    cases = [
        [[1, 2], [3, 4]],
        [[3, 4], [1, 2]],
        [[1, 2], []],
        [[], [1, 2]],
        [[1776, 1789], [7, 12], [4, 14, 23], [0, 1]],
        [[1, 2, 3], [30], [500, 100]],
        [[1, 2, 3], [], [500, 100]],
    ]
    for case in cases:
        print(
            "{}\n{}\n".format(
                " × ".join(str(c) for c in case),
                cartesian_product(case)
            )
        )