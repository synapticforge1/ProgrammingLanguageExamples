# Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def gnomesort(a):
  i,j,size = 1,2,len(a)
  while i < size:
    if a[i-1] <= a[i]:
      i,j = j, j+1
    else:
      a[i-1],a[i] = a[i],a[i-1]
      i -= 1
      if i == 0:
        i,j = j, j+1
  return a


if __name__ == "__main__":
    a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(map(str, a)))
    gnomesort(a)
    print(" ".join(map(str, a)))
