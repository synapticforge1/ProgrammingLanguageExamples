# Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for current Julia syntax (pair form of replace, no type parameter) and the shared test data (one string, both results). See ATTRIBUTION.md.
stripc0(a::String) = replace(a, r"[\x00-\x1f\x7f]" => "")
stripc0x(a::String) = replace(a, r"[^\x20-\x7e]" => "")

a = "\ba\x00b\n\rc\fdÃ"

println(stripc0(a))
println(stripc0x(a))
