# Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


# Park-Miller "minstd" generator, the same in every language: state starts at 1.
struct Minstd(Copyable, Movable):
    var state: Int

    def __init__(out self):
        self.state = 1

    def randrange(mut self, n: Int) -> Int:
        if n == 1:
            return 0
        self.state = self.state * 48271 % 2147483647
        return self.state % n


def one_of_n(mut rng: Minstd, n: Int) -> Int:
    var choice = -1
    for i in range(n):
        if rng.randrange(i + 1) == 0:
            choice = i
    return choice


def one_of_n_test(n: Int = 10, trials: Int = 1000000) -> List[Int]:
    var rng = Minstd()
    var bins = List[Int](length=n, fill=0)
    if n > 0:
        for _ in range(trials):
            bins[one_of_n(rng, n)] += 1
    return bins^


def main():
    print(one_of_n_test())
