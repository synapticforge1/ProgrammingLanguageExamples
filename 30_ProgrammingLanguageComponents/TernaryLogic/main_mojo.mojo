# Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Trit is a struct with operator overloads (__invert__, __and__, __or__, __xor__), like the Python class. Mojo has no
# eval(), so the expressions are built from a table of names and the operator is chosen by a function, not parsed.


struct Trit(Copyable, Equatable, Writable):
    # 0 = FALSE, 1 = TRUE, -1 = MAYBE (same coding as the Python class)
    var value: Int

    def __init__(out self, value: Int):
        self.value = value

    def __invert__(self) -> Trit:
        if self.value == 1:
            return Trit(0)
        if self.value == 0:
            return Trit(1)
        return Trit(-1)

    def __and__(self, other: Trit) -> Trit:
        if self.value == 0 or other.value == 0:
            return Trit(0)
        if self.value == 1 and other.value == 1:
            return Trit(1)
        return Trit(-1)

    def __or__(self, other: Trit) -> Trit:
        if self.value == 1 or other.value == 1:
            return Trit(1)
        if self.value == 0 and other.value == 0:
            return Trit(0)
        return Trit(-1)

    def __xor__(self, other: Trit) -> Trit:
        if self.value == -1 or other.value == -1:
            return Trit(-1)
        if self.value != other.value:
            return Trit(1)
        return Trit(0)

    def __eq__(self, other: Trit) -> Bool:
        return self.value == other.value

    def write_to(self, mut writer: Some[Writer]):
        if self.value > 0:
            writer.write("TRUE")
        elif self.value == 0:
            writer.write("FALSE")
        else:
            writer.write("MAYBE")


def trit_of(name: String) -> Trit:
    if name == "TRUE":
        return Trit(1)
    if name == "FALSE":
        return Trit(0)
    return Trit(-1)


def apply(op: String, a: Trit, b: Trit) -> Trit:
    if op == "&":
        return a & b
    if op == "|":
        return a | b
    return a ^ b


def main():
    # names as printed (TRUE is padded to the width of FALSE), and as looked up
    var shown: List[String] = ["FALSE", "TRUE ", "MAYBE"]
    var names: List[String] = ["FALSE", "TRUE", "MAYBE"]
    var ops: List[String] = ["&", "|", "^"]
    var op_help: List[String] = ["and", "or", "exclusive-or"]

    print("\nTrit logical inverse, '~'")
    for i in range(3):
        print("  ~" + shown[i] + " = " + String(~trit_of(names[i])))

    for k in range(3):
        print("\nTrit logical " + op_help[k] + ", '" + ops[k] + "'")
        for i in range(3):
            for j in range(3):
                var r = apply(ops[k], trit_of(names[i]), trit_of(names[j]))
                print("  " + shown[i] + " " + ops[k] + " " + shown[j] + " = " + String(r))
