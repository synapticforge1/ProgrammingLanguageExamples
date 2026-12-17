# Rosetta Code: Terminal control/Display an extended character - https://rosettacode.org/wiki/Terminal_control/Display_an_extended_character
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: stdout is set to UTF-8 so the pound sign is the bytes C2 A3 on every platform.
import sys
sys.stdout.reconfigure(encoding='utf-8')
print(u'\u00a3')
