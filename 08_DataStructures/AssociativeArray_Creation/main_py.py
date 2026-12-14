# Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from collections import namedtuple

if __name__ == "__main__":
    Triple = namedtuple('Triple', ['gold', 'silver', 'bronze'])
    
    olympic_medals = {}
    olympic_medals["United States"] = Triple(1072, 859, 749)
    olympic_medals["Soviet Union"] = Triple(473, 376, 355)
    olympic_medals["Great Britain"] = Triple(246, 276, 284)
    olympic_medals["Germany"] = Triple(252, 260, 270)
    
    for country, medals in olympic_medals.items():
        print(f"{country}: {medals}")
