# Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
# Transliterated from main_py.py (the Rosetta Code Julia solution needs the LibExpat package, which is not standard). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Julia's standard library has no XML parser, so a small hand-written tag search (plain elements and attributes
# only) stands in for the three XPath queries.
doc = read("rsc/test3.xml", String)

# Every start tag of an element called `tag`, in document order (the XPath //tag): the index of its '<'.
function findall_tag(tag)
    found = Int[]
    for m in eachmatch(r"<", doc)
        p = m.offset
        stop = p + length(tag)
        if stop + 1 <= lastindex(doc) && SubString(doc, p + 1, stop) == tag && doc[nextind(doc, stop)] in " >/\n\t\r"
            push!(found, p)
        end
    end
    return found
end

# The value of attribute `name` in the start tag at `open`.
function attribute(open, name)
    key = " $name=\""
    stop = findnext('>', doc, open)
    a = findnext(key, doc, open)
    (a === nothing || first(a) > stop) && return ""
    from = last(a) + 1
    return doc[from:prevind(doc, findnext('"', doc, from))]
end

# The text between the start tag at `open` and the next '<' (the text() of a leaf element).
function innertext(open)
    from = findnext('>', doc, open) + 1
    return doc[from:prevind(doc, findnext('<', doc, from))]
end

# //item[1]: the first item
item = findall_tag("item")[1]
println("For the first item :  upc = ", attribute(item, "upc"), " and stock = ", attribute(item, "stock"))

# //price/text()
print("\nThe prices of each item are : ")
for p in findall_tag("price")
    print(innertext(p), "  ")
end
println()

# //name
println("\nThe names of each item are as follows :")
for n in findall_tag("name")
    println("  ", innertext(n))
end
