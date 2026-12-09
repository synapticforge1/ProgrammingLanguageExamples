# Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from typing import List, TypeVar

T = TypeVar('T', bound=float)

def compare_lists(list1: List[T], list2: List[T]) -> int:
    for i in range(len(list1)):
        if len(list2) == i:
            return 1
        if list1[i] < list2[i]:
            return -1
        if list1[i] > list2[i]:
            return 1
    return 0 if len(list1) == len(list2) else -1

def main():
    lists = [
        [1, 2, 3, 4, 5],
        [1, 2, 1, 5, 2, 2],
        [1, 2, 1, 5, 2],
        [1, 2, 1, 5, 2],
        [1, 2, 1, 3, 2],
        [1, 2, 0, 4, 4, 0, 0, 0],
        [1, 2, 0, 4, 4, 1, 0, 0]
    ]
    
    for i, lst in enumerate(lists):
        print(f"list{i + 1} : {lst}")
    
    print()
    
    for i in range(len(lists) - 1):
        result = compare_lists(lists[i], lists[i + 1])
        print(f"list{i + 1} > list{i + 2} = {result > 0}")

if __name__ == "__main__":
    main()

