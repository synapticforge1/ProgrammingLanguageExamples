# Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def duration(seconds):
	t= []
	for dm in (60, 60, 24, 7):
		seconds, m = divmod(seconds, dm)
		t.append(m)
	t.append(seconds)
	return ', '.join('%d %s' % (num, unit)
			 for num, unit in zip(t[::-1], 'wk d hr min sec'.split())
			 if num)

if __name__=="__main__":
	for seconds in [7259, 86400, 6000000]:
		print("%7d sec = %s" % (seconds, duration(seconds)))
