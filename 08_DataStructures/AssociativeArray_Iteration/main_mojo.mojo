# Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo's Dict keeps insertion order, so iteration matches the other languages.


def main():
    var my_dict: Dict[String, Int] = {}
    my_dict["hello"] = 13
    my_dict["world"] = 31
    my_dict["!"] = 71

    # iterating over key-value pairs:
    for item in my_dict.items():
        print("key = " + item.key + ", value = " + String(item.value))

    # iterating over keys:
    for key in my_dict:
        print("key = " + key)
    # (is a shortcut for:)
    for key in my_dict.keys():
        print("key = " + key)

    # iterating over values:
    for value in my_dict.values():
        print("value = " + String(value))
