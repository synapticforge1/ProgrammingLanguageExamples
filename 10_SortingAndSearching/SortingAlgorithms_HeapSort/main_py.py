# Rosetta Code: Sorting algorithms/Heapsort - https://rosettacode.org/wiki/Sorting_algorithms/Heapsort
# Adapted from the Rosetta Code Python solution (GFDL 1.3), rewritten for Python 3 (integer division // instead of /). See ATTRIBUTION.md.
def heapsort(lst):
  ''' Heapsort. Note: this function sorts in-place (it mutates the list). '''

  # in pseudo-code, heapify only called once, so inline it here
  for start in range((len(lst)-2)//2, -1, -1):
    siftdown(lst, start, len(lst)-1)

  for end in range(len(lst)-1, 0, -1):
    lst[end], lst[0] = lst[0], lst[end]
    siftdown(lst, 0, end - 1)
  return lst

def siftdown(lst, start, end):
  root = start
  while True:
    child = root * 2 + 1
    if child > end: break
    if child + 1 <= end and lst[child] < lst[child + 1]:
      child += 1
    if lst[root] < lst[child]:
      lst[root], lst[child] = lst[child], lst[root]
      root = child
    else:
      break


if __name__ == "__main__":
    a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(map(str, a)))
    heapsort(a)
    print(" ".join(map(str, a)))
