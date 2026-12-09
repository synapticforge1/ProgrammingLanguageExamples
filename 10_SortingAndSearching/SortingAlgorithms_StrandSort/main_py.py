# Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
# Adapted from the Rosetta Code Python solution (GFDL 1.3), updated for Python 3 (print function) and the shared test data. See ATTRIBUTION.md.
def merge_list(a, b):
	out = []
	while len(a) and len(b):
		if a[0] < b[0]:
			out.append(a.pop(0))
		else:
			out.append(b.pop(0))
	out += a
	out += b
	return out

def strand(a):
	i, s = 0, [a.pop(0)]
	while i < len(a):
		if a[i] > s[-1]:
			s.append(a.pop(i))
		else:
			i += 1
	return s

def strand_sort(a):
	out = strand(a)
	while len(a):
		out = merge_list(out, strand(a))
	return out

data = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print(" ".join(map(str, data)))
print(" ".join(map(str, strand_sort(data))))
