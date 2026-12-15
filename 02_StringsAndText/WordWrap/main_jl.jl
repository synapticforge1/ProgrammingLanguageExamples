# Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
# Transliterated from main_go.go (Rosetta Code's Julia solution needs the TextWrap package; this uses the standard library only). Task text: GFDL 1.3. See ATTRIBUTION.md.
function wrap(text, line_width)
    words = split(text, ' ')
    wrapped = words[1]
    space_left = line_width - length(wrapped)
    for word in words[2:end]
        if length(word) + 1 > space_left
            wrapped *= "\n" * word
            space_left = line_width - length(word)
        else
            wrapped *= " " * word
            space_left -= 1 + length(word)
        end
    end
    return wrapped
end

txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour."

println(wrap(txt, 75))
println()
println(wrap(txt, 45))
println()
println(wrap(txt, 85))
