// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Transliterated from main_kt.kt (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    uint8[] data;
    try {
        FileUtils.get_data("rsc/favicon.ico", out data);
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        return;
    }
    print("%s\n", Base64.encode(data));
}
