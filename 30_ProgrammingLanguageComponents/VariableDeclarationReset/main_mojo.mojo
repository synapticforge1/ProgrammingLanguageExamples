# Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Scoping note (D73): in Python a name first assigned inside a loop body lives on after the loop and keeps
# its value from one iteration to the next, so `prev` can be set at the end of one pass and read in the
# next. In Mojo a `var` declared inside the loop body belongs to that body: it is created afresh on each
# pass and is gone at the end of it. So `prev` is declared once before the loop (it must outlive each
# pass), while `curr` is declared inside the body and starts new every iteration.


def main():
    var s: List[Int] = [1, 2, 2, 3, 4, 4, 5]

    var prev = 0  # declared outside the loop: keeps its value between iterations
    for i in range(len(s)):
        var curr = s[i]  # declared inside the body: a new variable on every iteration
        if i > 0 and curr == prev:
            print(i)
        prev = curr
