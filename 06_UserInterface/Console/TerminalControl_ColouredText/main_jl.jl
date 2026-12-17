# Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), which uses the AnsiColor package (D65: raw ANSI codes, standard library only). See ATTRIBUTION.md.
# NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
const ESC = "\e["
const RESET = ESC * "0m"

line(codes, text) = print(codes * text * RESET * "\n")

line(ESC * "31m", "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic")
line(ESC * "44m" * ESC * "33m", "What a cute console!")
line("", "This is an " * ESC * "1m" * "important" * ESC * "22m" * " word")
line(ESC * "33m", "Rosetta Code!")
line(ESC * "36m", "Rosetta Code!")
line(ESC * "32m", "Rosetta Code!")
line(ESC * "35m", "Rosetta Code!")
line(ESC * "43m" * ESC * "34m" * ESC * "1m", " "^40 * " == Good Bye!")
