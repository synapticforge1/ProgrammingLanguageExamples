# Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D50): prints both task results, controls stripped and then controls and extended characters stripped (was: only the combined result).
import sys

stripped_ctl = lambda s: "".join(i for i in s if ord(i) > 31 and ord(i) != 127)
stripped = lambda s: "".join(i for i in s if 31 < ord(i) < 127)

sys.stdout.reconfigure(encoding="utf-8")
print(stripped_ctl("\ba\x00b\n\rc\fd\xc3"))
print(stripped("\ba\x00b\n\rc\fd\xc3"))
