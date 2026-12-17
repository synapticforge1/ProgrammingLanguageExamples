# Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def main() raises:
    var out = 0
    var max_out = -1
    var max_times = List[String]()
    var text: String
    with open("rsc/mlijobs.txt", "r") as f:
        text = f.read()
    for job in text.split("\n"):
        if job.strip() == "":
            continue
        if "OUT" in job:
            out += 1
        else:
            out -= 1
        if out > max_out:
            max_out = out
            max_times = List[String]()
        if out == max_out:
            var fields = job.split()
            max_times.append(String(fields[3]))
    print("Maximum simultaneous license use is", max_out, "at the following times:")
    for t in max_times:
        print("  " + t)
