# Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: each result is printed with repr(), between quotes and with \t \r \n shown as escapes (was: the raw strings; raw tabs, bare CRs and trailing blanks do not compare reliably across languages).
s = ' \t \r \n String with spaces  \t  \r  \n  '
print(repr(s))
#' \t \r \n String with spaces  \t  \r  \n  '
print(repr(s.lstrip()))
#'String with spaces  \t  \r  \n  '
print(repr(s.rstrip()))
#' \t \r \n String with spaces'
print(repr(s.strip()))
#'String with spaces'
