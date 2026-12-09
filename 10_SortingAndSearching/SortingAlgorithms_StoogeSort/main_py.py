# Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
data = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
def stoogesort(L, i=0, j=None):
  if j is None:
    j = len(L) - 1
  if L[j] < L[i]:
    L[i], L[j] = L[j], L[i]
  if j - i > 1:
    t = (j - i + 1) // 3
    stoogesort(L, i  , j-t)
    stoogesort(L, i+t, j  )
    stoogesort(L, i  , j-t)
  return L

print(" ".join(map(str, data)))
stoogesort(data)
print(" ".join(map(str, data)))
