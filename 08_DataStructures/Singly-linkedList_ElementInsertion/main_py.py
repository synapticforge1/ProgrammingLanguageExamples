# Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def chain_insert(lst, at, item):
    while lst is not None:
        if lst[0] == at:
            lst[1] = [item, lst[1]]
            return
        else:
            lst = lst[1]
    raise ValueError(str(at) + " not found")


def show(lst):
    parts = []
    while lst is not None:
        parts.append(lst[0])
        lst = lst[1]
    print(" -> ".join(parts))


chain = ['A', ['B', None]]
show(chain)
chain_insert(chain, 'A', 'C')    # insert C following A
show(chain)
chain_insert(chain, 'B', 'D')    # insert D following the last element
show(chain)
