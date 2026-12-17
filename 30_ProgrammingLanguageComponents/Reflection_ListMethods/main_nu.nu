# Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no classes: a custom command plays a method. `scope commands` lists the commands known to the script; the
# program keeps the custom ones (the built-in commands are left out) and shows each one's doc comment, sorted by name.

# public
def my-public-method [] { }

# internal
def my-internal-method [] { }

# protected
def my-protected-method [] { }

# private
def my-private-method [] { }

# public (inherited)
def my-super-class-method [] { }

print "List of methods declared in MyClass and its superclasses:\n"
scope commands
| where type == "custom" and name starts-with "my-"
| sort-by name
| each {|c| print $"($c.name), ($c.description)" }
| ignore
