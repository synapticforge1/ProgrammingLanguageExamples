# Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
# Transliterated from main_py.py (the Rosetta Code Julia solution reports the Gtk4 screen size, not the terminal). Task text: GFDL 1.3. See ATTRIBUTION.md.
rows, columns = 25, 80 # fallback when stdout is not a console (D65)
if stdout isa Base.TTY
    rows, columns = displaysize(stdout)
end
println("(", columns, ", ", rows, ")")
