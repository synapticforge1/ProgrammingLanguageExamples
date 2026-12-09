# Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from pprint import pprint
for tree in [
	        (1, 2, 3, 4, 5, 6, 7, 8), (1, (( 2, 3 ),
			(4, (5, ((6, 7), 8))))),
	        ((((1, 2), 3), 4), 5, 6, 7, 8)
			]:
	print("\nTree %r can be pprint'd as:" % (tree, ))
	pprint(tree, indent=1, width=1)