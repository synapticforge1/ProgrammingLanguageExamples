# Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
# Transliterated from main_py.py (Rosetta Code has no Julia solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Julia has no methods inside types: a "method" is a function dispatching on its first argument.
struct MyClass end

instance_method(::MyClass, s) = println(s)
static_method(s) = println(s)

mc = MyClass()
instance_method(mc, "Hello instance world!")
static_method("Hello static world!")
