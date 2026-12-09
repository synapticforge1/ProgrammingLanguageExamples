# Python does not have a direct equivalent of Perl's MONKEY-SEE-NO-EVAL feature.
# However, Python's eval function can be used carefully for similar purposes.
# Note: Using eval() can be dangerous and is generally discouraged for untrusted input.

a, b = -5, 7
ans = print(eval('abs(a * b)'))  # => 35