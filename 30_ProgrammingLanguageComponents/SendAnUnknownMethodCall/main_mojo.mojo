# Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo is statically typed and has no getattr, so a method chosen by name at run time needs an explicit
# dispatch: Example.call matches the name string and calls the method (an unknown name raises an error).


struct Example:
    def __init__(out self):
        pass

    def foo(self, x: Int) -> Int:
        return 42 + x

    def call(self, name: String, x: Int) raises -> Int:
        if name == "foo":
            return self.foo(x)
        raise Error("no method named " + name)


def main() raises:
    var name = "foo"
    print(Example().call(name, 5))  # => 47
