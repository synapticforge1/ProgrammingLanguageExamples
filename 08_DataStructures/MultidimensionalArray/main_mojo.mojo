# Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no NumPy-style array library, so a 2-D array is kept in one flat List; `fortran` selects column-major storage.

struct Matrix(Copyable):
    var data: List[Int]
    var rows: Int
    var cols: Int
    var fortran: Bool

    def __init__(out self, values: List[Int], rows: Int, cols: Int, fortran: Bool):
        # `values` are given in logical row-major order and stored in the chosen memory order.
        self.rows = rows
        self.cols = cols
        self.fortran = fortran
        self.data = List[Int]()
        for _ in range(rows * cols):
            self.data.append(0)
        for r in range(rows):
            for c in range(cols):
                self.data[self.index(r, c)] = values[r * cols + c]

    def index(self, r: Int, c: Int) -> Int:
        if self.fortran:
            return c * self.rows + r
        return r * self.cols + c

    def get(self, r: Int, c: Int) -> Int:
        return self.data[self.index(r, c)]

    def show(self):
        for r in range(self.rows):
            var line = String("[[" if r == 0 else " [")
            for c in range(self.cols):
                if c > 0:
                    line += " "
                line += String(self.get(r, c))
            line += "]]" if r == self.rows - 1 else "]"
            print(line)

    # Flatten in logical (row-major) order, like reshape(-1).
    def reshape(self) -> List[Int]:
        var out = List[Int]()
        for r in range(self.rows):
            for c in range(self.cols):
                out.append(self.get(r, c))
        return out^

    # Flatten column by column, like reshape(-1, order='F').
    def reshape_order_f(self) -> List[Int]:
        var out = List[Int]()
        for c in range(self.cols):
            for r in range(self.rows):
                out.append(self.get(r, c))
        return out^

def fmt(v: List[Int]) -> String:
    var s = String("[")
    for i in range(len(v)):
        if i > 0:
            s += " "
        s += String(v[i])
    return s + "]"

def main():
    var values: List[Int] = [1, 2, 3, 4]
    var a = Matrix(values, 2, 2, False)
    print("a:")
    a.show()
    print()
    var b = Matrix(values, 2, 2, True)
    print("b:")
    b.show()
    print()
    print("reshaped a:")
    print(fmt(a.reshape()))
    print()
    print("reshaped b:")
    print(fmt(b.reshape()))
    print()
    print("reshaped b order a:")
    print(fmt(b.reshape_order_f()))
