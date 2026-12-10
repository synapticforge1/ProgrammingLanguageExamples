# Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def cartesian_product(lists):
    res = []
    list_iter = iter(lists)
    
    try:
        first_list = next(list_iter)
        for i in first_list:
            res.append([i])
    except StopIteration:
        return res

    for l in list_iter:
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
        [[1, 2, 3], [], [500, 100]]
    ]
    
    for case in cases:
        print(f"{' x '.join(str(lst) for lst in case)}")
        print(f"{cartesian_product(case)}\n")