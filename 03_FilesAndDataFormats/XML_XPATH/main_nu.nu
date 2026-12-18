# Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# `open` parses the file with Nu's `from xml` into records {tag, attributes, content}; find-all is the XPath //tag.
def find-all [tag: string]: record -> list {
    let node = $in
    let kids = if (($node.content | describe) !~ '^string') { $node.content } else { [] }
    let here = if $node.tag == $tag { [$node] } else { [] }
    $here | append ($kids | each {|k| $k | find-all $tag } | flatten)
}

def text-of []: record -> string {
    $in.content | each {|c| $c.content } | str join ''
}

let doc = open rsc/test3.xml

# //item[1]: the first item
let first = ($doc | find-all item | first)
print $"For the first item :  upc = ($first.attributes.upc) and stock = ($first.attributes.stock)"

# //price/text()
print -n "\nThe prices of each item are : "
for p in ($doc | find-all price) {
    print -n $"($p | text-of)  "
}
print ""

# //name
print "\nThe names of each item are as follows :"
for n in ($doc | find-all name) {
    print $"  ($n | text-of)"
}
