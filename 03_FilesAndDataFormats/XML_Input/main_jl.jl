# Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for this toolchain: its LightXML package is not part of the standard library, so a small hand-written scanner replaces parse_string/root/attribute; the shared test data and the walk (print the Name of every Student element) are kept. See ATTRIBUTION.md.
docstr = """
<Students>
    <Student Name="April" Gender="F" DateOfBirth="1989-01-02" />
    <Student Name="Bob" Gender="M"  DateOfBirth="1990-03-04" />
    <Student Name="Chad" Gender="M"  DateOfBirth="1991-05-06" />
    <Student Name="Dave" Gender="M"  DateOfBirth="1992-07-08">
        <Pet Type="dog" Name="Rover" />
    </Student>
    <Student DateOfBirth="1993-09-10" Gender="F" Name="&#x00C9;mily" />
</Students>
"""

# Decode the XML entities and character references of an attribute value.
function decode(s::AbstractString)
    out = IOBuffer()
    i = firstindex(s)
    while i <= lastindex(s)
        c = s[i]
        if c == '&'
            semi = findnext(';', s, i)
            if semi !== nothing
                r = s[nextind(s, i):prevind(s, semi)]
                if length(r) > 1 && r[1] == '#'
                    cp = r[2] == 'x' ? parse(UInt32, r[3:end]; base = 16) : parse(UInt32, r[2:end])
                    print(out, Char(cp))
                elseif r == "amp"
                    print(out, '&')
                elseif r == "lt"
                    print(out, '<')
                elseif r == "gt"
                    print(out, '>')
                elseif r == "quot"
                    print(out, '"')
                elseif r == "apos"
                    print(out, '\'')
                end
                i = nextind(s, semi)
                continue
            end
        end
        print(out, c)
        i = nextind(s, i)
    end
    return String(take!(out))
end

isnamechar(c::Char) = isletter(c) || isdigit(c) || c in "_:-."

function printnames(xml::AbstractString)
    p = 1
    n = length(xml)
    while p <= n
        if xml[p] != '<'
            p += 1
            continue
        end
        p += 1
        if p > n || xml[p] in "/!?"
            continue
        end
        ns = p
        while p <= n && isnamechar(xml[p])
            p += 1
        end
        isstudent = xml[ns:p-1] == "Student"
        while p <= n && xml[p] != '>'
            while p <= n && (isspace(xml[p]) || xml[p] == '/')
                p += 1
            end
            (p > n || xml[p] == '>') && break
            an = p
            while p <= n && xml[p] != '=' && !isspace(xml[p]) && xml[p] != '>'
                p += 1
            end
            attr = xml[an:p-1]
            while p <= n && isspace(xml[p])
                p += 1
            end
            (p > n || xml[p] != '=') && continue
            p += 1
            while p <= n && isspace(xml[p])
                p += 1
            end
            q = xml[p]
            p += 1
            vs = p
            while p <= n && xml[p] != q
                p += 1
            end
            value = xml[vs:p-1]
            p <= n && (p += 1)
            if isstudent && attr == "Name"
                println(decode(value))
            end
        end
    end
end

printnames(docstr)
