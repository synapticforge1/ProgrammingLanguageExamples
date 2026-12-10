# Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def powersetlist(s):
    r = [[]]
    for e in s:
        print("r: %-55r e: %r" % (r,e))
        r += [x+[e] for x in r]
    return r

if __name__=="__main__":
    s= [0,1,2,3]    
    print("\npowersetlist(%r) =\n  %r" % (s, powersetlist(s)))