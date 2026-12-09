# Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def sort_disjoint_sublist(data, indices):
	indices = sorted(indices)
	values  = sorted(data[i] for i in indices)
	for index, value in zip(indices, values):
		data[index] = value

if __name__=="__main__":		
	d = [7, 6, 5, 4, 3, 2, 1, 0]
	i = set([6, 1, 7])
	sort_disjoint_sublist(d, i)
	print(d)
	# [7, 0, 5, 4, 3, 2, 1, 6]