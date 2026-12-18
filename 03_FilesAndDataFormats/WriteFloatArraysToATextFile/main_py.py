# Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): works in a fresh work_py/ folder (removed at the end, retrying because Windows can briefly hold a deleted file) and prints only the file's lines, relative to it.
# Changed: writes the task's format (%.3g, a tab, %.5g, no column padding: the task shows "1<tab>1" and "1e+11<tab>3.1623e+05") and no longer prints the y list.
import os
import shutil
import math
import time


def remove_work(work):
    # Windows can briefly hold a deleted file, so removal retries
    for _ in range(50):
        shutil.rmtree(work, ignore_errors=True)
        if not os.path.exists(work):
            return
        time.sleep(0.02)
    raise OSError("cannot remove " + work)


def write_dat(filename: str, x: list[float], y: list[float],
              x_precision: int = 3, y_precision: int = 5) -> None:
    x_strs = [f"{v:.{x_precision}g}" for v in x]
    y_strs = [f"{v:.{y_precision}g}" for v in y]

    lines = [f"{xs}\t{ys}" for xs, ys in zip(x_strs, y_strs)]

    with open(filename, 'w') as f:
        f.write('\n'.join(lines) + '\n')

if __name__ == "__main__":
    script_dir = os.path.dirname(os.path.abspath(__file__))
    work = os.path.join(script_dir, "work_py")
    remove_work(work)
    os.makedirs(work, exist_ok=True)
    path = os.path.join(work, "sqrt.dat")

    x = [1, 2, 3, 1e11]
    y = [math.sqrt(v) for v in x]

    write_dat(path, x, y)

    # check
    with open(path) as f:
        print(f.read(), end="")

    remove_work(work)
