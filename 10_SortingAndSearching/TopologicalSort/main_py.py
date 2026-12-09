# Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from graphlib import TopologicalSorter, CycleError

#   LIBRARY     mapped_to   LIBRARY DEPENDENCIES
def make_data(dw01_extra=''):
    return {
        'des_system_lib':   set('std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee'.split()),
        'dw01':             set(('ieee dw01 dware gtech ' + dw01_extra).split()),
        'dw02':             set('ieee dw02 dware'.split()),
        'dw03':             set('std synopsys dware dw03 dw02 dw01 ieee gtech'.split()),
        'dw04':             set('dw04 ieee dw01 dware gtech'.split()),
        'dw05':             set('dw05 ieee dware'.split()),
        'dw06':             set('dw06 ieee dware'.split()),
        'dw07':             set('ieee dware'.split()),
        'dware':            set('ieee dware'.split()),
        'gtech':            set('ieee gtech'.split()),
        'ramlib':           set('std ieee'.split()),
        'std_cell_lib':     set('ieee std_cell_lib'.split()),
        'synopsys':         set(),
        }

def levels(data):
    # Ignore self dependencies
    for k, v in data.items():
        v.discard(k)

    ts = TopologicalSorter(data)
    ts.prepare()                       # raises CycleError for un-orderable data
    result = []
    while ts.is_active():
        ready = sorted(ts.get_ready())  # everything that can be compiled now
        result.append(ready)
        ts.done(*ready)
    return result

if __name__ == "__main__":
    print("Compile order, one dependency level per line:")
    for i, level in enumerate(levels(make_data()), 1):
        print(f"{i}: {' '.join(level)}")
    print("\nWith dw04 added to the dependencies of dw01:")
    try:
        levels(make_data('dw04'))
        print("orderable")
    except CycleError:
        print("unorderable: dependency cycle detected")
