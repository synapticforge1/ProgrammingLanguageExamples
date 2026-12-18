# Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: prints the serialized sample in compact form and the loaded foo and bar, the same lines every language prints (the Python repr lines differ per language).
import json

if __name__=="__main__":
    data = json.loads('{ "foo": 1, "bar": [10, "apples"] }')
    sample = { "blue": [1,2], "ocean": "water" }
    json_string = json.dumps(sample, separators=(",", ":"))
    print(json_string)
    print("foo =", data["foo"])
    print("bar =", json.dumps(data["bar"], separators=(",", ":")))
