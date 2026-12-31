# Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
# Transliterated from main_c.c (the Rosetta Code Julia solution hands the text to Julia's own parser and prints a different result format, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Reads the statements from ARGS[1] when given, otherwise rsc/input.txt; an exception replaces C's longjmp.
struct Failed <: Exception end

mutable struct State
    src::String   # the statement being checked
    pos::Int      # current position in it (0-based, as in C)
end

const st = State("", 0)

ch(i) = i < ncodeunits(st.src) ? Char(codeunit(st.src, i + 1)) : '\0'
isspace_(c) = c == ' ' || ('\t' <= c <= '\r')
isdigit_(c) = '0' <= c <= '9'
isalpha_(c) = 'a' <= c <= 'z' || 'A' <= c <= 'Z'
isalnum_(c) = isdigit_(c) || isalpha_(c)

function at(c)
    if ch(st.pos) == c
        st.pos += 1
        return true
    end
    return false
end

function test(s)
    n = length(s)
    return st.pos + n <= ncodeunits(st.src) && SubString(st.src, st.pos + 1, st.pos + n) == s &&
           !isalnum_(ch(st.pos + n)) && ch(st.pos + n) != '_'
end

function is(s)
    if test(s)
        st.pos += length(s)
        return true
    end
    return false
end

function error_(message)
    print("false  ", st.src, "\n", " "^(st.pos + 7), "^ ", message, "\n")
    throw(Failed())
end

skipspace() = while isspace_(ch(st.pos)); st.pos += 1; end

function expr(level)
    skipspace()
    if at('(')
        expr(0)
        at(')') || error_("missing close paren")
    elseif level <= 4 && is("not")
        expr(6)
    elseif test("or") || test("and") || test("not")
        error_("expected a primary, found an operator")
    elseif isdigit_(ch(st.pos))
        while isdigit_(ch(st.pos)); st.pos += 1; end
    elseif isalpha_(ch(st.pos))
        while isalnum_(ch(st.pos)) || ch(st.pos) == '_'; st.pos += 1; end
    else
        error_("expected a primary")
    end

    while true # then look for zero or more valid following operators
        skipspace()
        if level <= 2 && is("or")
            expr(3)
        elseif level <= 3 && is("and")
            expr(4)
        elseif level <= 4 && (at('=') || at('<'))
            expr(5)
        elseif level == 5 && (ch(st.pos) == '=' || ch(st.pos) == '<')
            error_("non-associative")
        elseif level <= 6 && (at('+') || at('-'))
            expr(7)
        elseif level <= 7 && (at('*') || at('/'))
            expr(8)
        else
            break
        end
    end
end

function parse(source)
    st.src = source
    st.pos = 0
    try
        expr(0)
        st.pos < ncodeunits(st.src) && error_("unexpected character following valid parse")
        print(" true  ", st.src, "\n")
    catch e
        e isa Failed || rethrow()
    end
end

path = isempty(ARGS) ? "rsc/input.txt" : ARGS[1]
for raw in split(read(path, String), "\n")
    line = rstrip(raw, '\r')
    isempty(line) || parse(String(line))
end
