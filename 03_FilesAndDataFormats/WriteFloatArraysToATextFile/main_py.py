import os
import math

def write_dat(filename: str, x: list[float], y: list[float],
              x_precision: int = 3, y_precision: int = 5) -> None:
    x_strs = [f"{v:.{x_precision}g}" for v in x]
    y_strs = [f"{v:.{y_precision}g}" for v in y]

    max_x = max(len(s) for s in x_strs)
    max_y = max(len(s) for s in y_strs)

    lines = [
        f"{xs.rjust(max_x)}\t{ys.ljust(max_y)}"
        for xs, ys in zip(x_strs, y_strs)
    ]

    with open(filename, 'w') as f:
        f.write('\n'.join(lines))

if __name__ == "__main__":
    script_dir = os.path.dirname(os.path.abspath(__file__))
    path = os.path.join(script_dir, "sqrt_py.dat")

    x = [1, 2, 3, 1e11]
    y = [math.sqrt(v) for v in x]

    print(y)

    write_dat(path, x, y)

    # check
    with open(path) as f:
        print(f.read())