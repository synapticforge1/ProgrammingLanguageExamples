# Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo is statically typed, so `example.grill()` is normally a compile error. Mojo 1.2 does have a
# `__getattr__` hook, but it returns a value for `example.name`; it does not see the call arguments. The hook
# therefore returns a small `Handler` that remembers the name, and `Handler.__call__(*args: String)` takes the
# arguments; Mojo has no untyped *args, so they must all be Strings.

struct Handler(Copyable):
    var name: String

    def __init__(out self, name: String):
        self.name = name

    def __call__(self, *args: String):
        print("tried to handle unknown method " + self.name)
        if len(args) > 0:
            var parts = List[String]()
            for a in args:
                parts.append(repr(a))
            var shown = ", ".join(parts)
            if len(args) == 1:
                shown += ","
            print("it had arguments: (" + shown + ")")

struct Example:
    def __init__(out self):
        pass

    def foo(self):
        print("this is foo")

    def bar(self):
        print("this is bar")

    def __getattr__(self, name: String) -> Handler:
        return Handler(name)

def main():
    var example = Example()

    example.foo()  # prints "this is foo"
    example.bar()  # prints "this is bar"
    example.grill()  # prints "tried to handle unknown method grill"
    example.ding("dong")  # prints "tried to handle unknown method ding" and "it had arguments: ('dong',)"
