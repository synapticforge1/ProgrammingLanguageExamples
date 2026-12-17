# Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Example(object):
     def foo(self, x):
             return 42 + x

name = "foo"
print(getattr(Example(), name)(5))      # => 47
