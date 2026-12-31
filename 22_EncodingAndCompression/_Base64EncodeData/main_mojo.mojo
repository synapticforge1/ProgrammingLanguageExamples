# Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed (D34): Mojo has no HTTP library, so it always reads the saved rsc/favicon.ico (as the Python does with RC_OFFLINE=1).
from std.base64 import b64encode


def main() raises:
    var data: List[UInt8]
    with open("rsc/favicon.ico", "r") as f:
        data = f.read_bytes()
    print(b64encode(Span(data)))
