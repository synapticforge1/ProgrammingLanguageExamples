# Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo 1.2 has no public threads or tasks, so one timer loop sleeps until each wake-up time (as main_grain.gr).
from std.time import perf_counter_ns, sleep


# One wake-up time per value (value * 0.05 s); the loop waits for the earliest time not yet reached and takes that value.
def sleepsort(values: List[Int]) -> List[Int]:
    var start = Int(perf_counter_ns())
    var wake = List[Int]()
    var pending = List[Int]()
    for i in range(len(values)):
        wake.append(start + values[i] * 50_000_000)
        pending.append(i)
    var result = List[Int]()
    while len(pending) > 0:
        var best = 0
        for k in range(1, len(pending)):
            if wake[pending[k]] < wake[pending[best]]:
                best = k
        var i = pending[best]
        var now = Int(perf_counter_ns())
        if now < wake[i]:
            sleep(Float64(wake[i] - now) / 1e9)
        result.append(values[i])
        _ = pending.pop(best)
    return result^


def main():
    var x: List[Int] = [3, 1, 4, 1, 5, 9, 2, 6]
    print(" ".join(x))
    print(" ".join(sleepsort(x)))
