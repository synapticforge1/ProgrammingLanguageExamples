# Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D55): the comment after the print said "=> 3"; the result is 35 (comment only, no change in behaviour).
# Python does not have a direct equivalent of Perl's MONKEY-SEE-NO-EVAL feature.
# However, Python's eval function can be used carefully for similar purposes.
# Warning (security): eval runs any code in its text. Never give it text from outside, such as typed input, a file or a web page.

a, b = -5, 7
ans = print(eval('abs(a * b)'))  # => 35
