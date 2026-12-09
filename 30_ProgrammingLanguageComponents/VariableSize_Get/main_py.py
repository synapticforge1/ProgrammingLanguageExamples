from array import array
argslist = [('l', []), ('c', 'hello world'), ('u', u'hello \u2641'),
	('l', [1, 2, 3, 4, 5]), ('d', [1.0, 2.0, 3.14])]
for typecode, initializer in argslist:
	a = array(typecode, initializer)
	print(a, '\tSize =', a.buffer_info()[1] * a.itemsize)
	del a