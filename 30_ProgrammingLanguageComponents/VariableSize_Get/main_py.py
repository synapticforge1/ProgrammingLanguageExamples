# Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: typecode 'c' (Python 2 only) became 'b' with bytes, and stdout is set to UTF-8 so the 'u' array prints; the program now runs on Python 3.
import sys
sys.stdout.reconfigure(encoding='utf-8')
from array import array
argslist = [('l', []), ('b', b'hello world'), ('u', u'hello \u2641'),
	('l', [1, 2, 3, 4, 5]), ('d', [1.0, 2.0, 3.14])]
for typecode, initializer in argslist:
	a = array(typecode, initializer)
	print(a, '\tSize =', a.buffer_info()[1] * a.itemsize)
	del a
