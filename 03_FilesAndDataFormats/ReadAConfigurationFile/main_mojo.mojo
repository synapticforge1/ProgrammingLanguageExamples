# Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


# Parallel lists keep insertion order, like the Python dict.
def put(mut keys: List[String], mut values: List[String], key: String, value: String):
    for i in range(len(keys)):
        if keys[i] == key:
            values[i] = value
            return
    keys.append(key)
    values.append(value)


def main() raises:
    var f = open("rsc/rosetta.conf", "r")
    var text = f.read()
    f.close()

    var keys: List[String] = []
    var values: List[String] = []
    put(keys, values, "Needs Peeling", "true")

    for raw in text.split("\n"):
        var stripped = raw.strip()
        var line = String(stripped)
        if line.byte_length() == 0 or line.startswith("#") or line.startswith(";"):
            continue

        var key = line.copy()
        var value = String("")
        var space = line.find(" ")
        if space >= 0:
            key = String(line[byte=0:space])
            value = String(line[byte=space + 1 : line.byte_length()])

        if key == "FULLNAME":
            put(keys, values, "Full Name", value)
        elif key == "FAVOURITEFRUIT":
            put(keys, values, "Favorite Fruit", value)
        elif key == "NEEDSPEELING":
            put(keys, values, "Needs Peeling", value)
        elif key == "SEEDSREMOVED":
            put(keys, values, "Seeds Removed", value)
        elif key == "OTHERFAMILY":
            var items: List[String] = []
            for part in value.split(","):
                var item = String(part.strip())
                items.append("'" + item + "'")
            put(keys, values, "Other Family", "[" + ", ".join(items) + "]")
        else:
            print("Encountered unexpected key " + key + "=" + value)

    for i in range(len(keys)):
        print(keys[i] + ":")
        print(values[i])
        print()
