# Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for the standard library only: LightXML is a package, so the elements are written by hand with entity substitution. See ATTRIBUTION.md.
dialog = [("April", "Bubbly: I'm > Tam and <= Emily"),
          ("Tam O'Shanter", "Burns: \"When chapman billies leave the street ...\""),
          ("Emily", "Short & shrift")]

escape_text(s) = replace(s, "&" => "&amp;", "<" => "&lt;", ">" => "&gt;")
escape_attribute(s) = replace(escape_text(s), "\"" => "&quot;")

println("<CharacterRemarks>")
for (name, remarks) in dialog
    println("    <Character name=\"", escape_attribute(name), "\">", escape_text(remarks), "</Character>")
end
println("</CharacterRemarks>")
