// Rosetta Code: Base64 decode data - https://rosettacode.org/wiki/Base64_decode_data
// Written for this collection from the task description (Rosetta Code has no Vala solution); decoding comes from GLib's Base64. Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
	var data = "VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g=";
	uint8[] decoded = Base64.decode(data);
	print("%s\n", (string) decoded);
}
