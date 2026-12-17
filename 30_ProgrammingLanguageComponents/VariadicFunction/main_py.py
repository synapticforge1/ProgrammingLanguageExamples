# Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: the old file only looped over a list and defined no variadic function; it now follows the Rosetta Code Python solution (print_all(*things)) and keeps the old list as the runtime argument list.
def print_all(*things):
    for x in things:
        print(x)


print_all("Mary", "had", "a", "little", "lamb")
args = ["Rosetta", "Code", "Is", "Awesome!"]
print_all(*args)
