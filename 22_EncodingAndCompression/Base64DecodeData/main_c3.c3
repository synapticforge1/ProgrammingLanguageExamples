// Rosetta Code: Base64 decode data - https://rosettacode.org/wiki/Base64_decode_data
// Transliterated from main_java.java (Rosetta Code has no C3 solution); decoding comes from std::encoding::base64. Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io, std::encoding::base64;

fn void main()
{
	String data = "VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g=";
	char[] decoded = base64::decode(mem, data)!!;
	io::printn((String)decoded);
}
