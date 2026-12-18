# Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


struct MyClass:
    def __init__(out self):
        pass

    # A static method has no self; Mojo marks it with @staticmethod.
    @staticmethod
    def static_method(s: String):
        print(s)

    def instance_method(self, s: String):
        print(s)


def main():
    var mc = MyClass()
    mc.instance_method("Hello instance world!")
    MyClass.static_method("Hello static world!")
