# Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from collections import defaultdict

def trstring(oldstring, repdict):
    seen, newchars = defaultdict(lambda:1, {}), []
    
    for c in oldstring:
        i = seen[c]
        newchars.append(repdict[c][i] if c in repdict and i in repdict[c] else c)
        seen[c] += 1

    return ''.join(newchars)

if __name__=="__main__":
    rep = {'a' : {1 : 'A', 2 : 'B', 4 : 'C', 5 : 'D'}, 'b' : {1 : 'E'}, 'r' : {2 : 'F'}}
    print('abracadabra ->', trstring('abracadabra', rep))