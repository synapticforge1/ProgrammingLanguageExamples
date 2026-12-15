# Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D47): dropped the <class ...> type line and the is / is not identity lines; kept the comparison lines
# (a blank line now starts each group); one space in "strictly less/greater than"; compare(5.0, 5) became compare(5, 5)
# because a float and an int cannot be compared the same way in every language.
def compare(a, b):
    print()
    if a <  b:      print('%r is strictly less than %r' % (a, b))
    if a <= b:      print('%r is less than or equal to %r' % (a, b))
    if a >  b:      print('%r is strictly greater than %r' % (a, b))
    if a >= b:      print('%r is greater than or equal to %r' % (a, b))
    if a == b:      print('%r is equal to %r' % (a, b))
    if a != b:      print('%r is not equal to %r' % (a, b))

if __name__=="__main__":
    compare('YUP', 'YUP')
    compare('BALL', 'BELL')
    compare('24', '123')
    compare(24, 123)
    compare(5, 5)
