# Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no graphlib: the level-by-level ordering is written by hand (repeatedly take every node whose dependencies are done).


def words(s: String) -> List[String]:
    var out: List[String] = []
    for p in s.split(" "):
        out.append(String(p))
    return out^


def make_data(dw01_extra: String) -> List[List[String]]:
    # Each entry: library name first, then its dependencies.
    var data: List[List[String]] = []
    data.append(words("des_system_lib std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee"))
    data.append(words(("dw01 ieee dw01 dware gtech " + dw01_extra)))
    data.append(words("dw02 ieee dw02 dware"))
    data.append(words("dw03 std synopsys dware dw03 dw02 dw01 ieee gtech"))
    data.append(words("dw04 dw04 ieee dw01 dware gtech"))
    data.append(words("dw05 dw05 ieee dware"))
    data.append(words("dw06 dw06 ieee dware"))
    data.append(words("dw07 ieee dware"))
    data.append(words("dware ieee dware"))
    data.append(words("gtech ieee gtech"))
    data.append(words("ramlib std ieee"))
    data.append(words("std_cell_lib ieee std_cell_lib"))
    data.append(words("synopsys"))
    return data^


def index_of(mut names: List[String], mut ids: Dict[String, Int], name: String) -> Int:
    var found = ids.get(name)
    if found:
        return found.value()
    var n = len(names)
    names.append(name)
    ids[name] = n
    return n


# Returns the levels, or sets ok to False when there is a cycle.
def levels(data: List[List[String]], mut ok: Bool) -> List[List[String]]:
    var names: List[String] = []
    var ids = Dict[String, Int]()
    var deps: List[List[Int]] = []
    for row in data:
        var node = index_of(names, ids, String(row[0]))
        while len(deps) < len(names):
            deps.append([])
        for j in range(1, len(row)):
            var w = String(row[j])
            if w.byte_length() == 0 or w == row[0]:  # ignore self dependencies
                continue
            var d = index_of(names, ids, w)
            while len(deps) < len(names):
                deps.append([])
            deps[node].append(d)
    var done: List[Bool] = []
    for _ in range(len(names)):
        done.append(False)
    var result: List[List[String]] = []
    var remaining = len(names)
    ok = True
    while remaining > 0:
        var ready: List[String] = []
        var ready_ids: List[Int] = []
        for i in range(len(names)):
            if done[i]:
                continue
            var all_done = True
            for d in deps[i]:
                if not done[d]:
                    all_done = False
                    break
            if all_done:
                ready.append(names[i])
                ready_ids.append(i)
        if len(ready) == 0:
            ok = False
            return result^
        sort(ready)
        for i in ready_ids:
            done[i] = True
        remaining -= len(ready_ids)
        result.append(ready^)
    return result^


def main() raises:
    print("Compile order, one dependency level per line:")
    var ok = True
    var lv = levels(make_data(""), ok)
    for i in range(len(lv)):
        print(String(i + 1) + ": " + " ".join(lv[i]))
    print("\nWith dw04 added to the dependencies of dw01:")
    _ = levels(make_data("dw04"), ok)
    if ok:
        print("orderable")
    else:
        print("unorderable: dependency cycle detected")
