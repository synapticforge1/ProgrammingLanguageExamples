# Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Builds the document as a Nu record and serializes it with `to xml`; the declaration is printed by hand.
let doc = {tag: root, attributes: {}, content: [
    {tag: element, attributes: {}, content: [{tag: null, attributes: null, content: "Some text here"}]}
]}
print '<?xml version="1.0" ?>'
print ($doc | to xml --indent 4)
