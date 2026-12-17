# Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
# Adapted from the Rosetta Code Nu solution (GFDL 1.3), updated for the shared output (D65: fallback 80 x 25 when stdout is not a console). See ATTRIBUTION.md.
let size = if (is-terminal --stdout) { term size } else { {columns: 80, rows: 25} }
let x = $size.columns
let y = $size.rows
print $"\(($x), ($y)\)"
