# Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Interactive session (D54):
#    $ python
#    >>> def f(string1, string2, separator):
#    ...     return separator.join([string1, "", string2])
#    ...
#    >>> f("Rosetta", "Code", ":")
#    'Rosetta::Code'
#    >>>
# This program runs the same definition and call as a file.


def f(string1, string2, separator):
    return separator.join([string1, '', string2])


print(f('Rosetta', 'Code', ':'))
