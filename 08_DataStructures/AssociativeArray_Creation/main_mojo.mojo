# Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no namedtuple, so Triple is a small struct that prints like Python's namedtuple.

@fieldwise_init
struct Triple(Copyable):
    var gold: Int
    var silver: Int
    var bronze: Int

    def text(self) -> String:
        return String(
            "Triple(gold=", self.gold, ", silver=", self.silver,
            ", bronze=", self.bronze, ")",
        )


def main():
    var olympic_medals = Dict[String, Triple]()
    olympic_medals["United States"] = Triple(1072, 859, 749)
    olympic_medals["Soviet Union"] = Triple(473, 376, 355)
    olympic_medals["Great Britain"] = Triple(246, 276, 284)
    olympic_medals["Germany"] = Triple(252, 260, 270)

    for item in olympic_medals.items():
        print(item.key + ": " + item.value.text())
