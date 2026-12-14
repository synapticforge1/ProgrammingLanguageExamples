// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <cstdint>
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>

struct utf8 {
	char mask;            /* char data will be bitwise ANDed with this binary number */
	char start;           /* start index of the bytes of current char in a utf-8 encoded character */
	uint32_t begin;       /* beginning of codepoint range */
	uint32_t end;         /* end of codepoint range */
	uint32_t bits_stored; /* the number of bits from the codepoint that fit in the char */
};

const std::vector<utf8> utf8s = {
	/*    mask                          start        begin    end       bits */
	utf8{ 0b00111111, static_cast<char>(0b10000000), 0,       0,        6 },
	utf8{ 0b01111111, static_cast<char>(0b00000000), 0000,    0177,     7 },
	utf8{ 0b00011111, static_cast<char>(0b11000000), 0200,    03777,    5 },
	utf8{ 0b00001111, static_cast<char>(0b11100000), 04000,   0177777,  4 },
	utf8{ 0b00000111, static_cast<char>(0b11110000), 0200000, 04177777, 3 } };

uint32_t codepoint_size(const uint32_t& codepoint) {
	uint32_t size = 0;
	for ( const utf8& utf : utf8s ) {
		if ( ( codepoint >= utf.begin ) && ( codepoint <= utf.end ) ) {
			break;
		}
		size++;
	}
	return size;
}

uint32_t utf8_size(const char& ch) {
	uint32_t size = 0;
	for ( const utf8& utf : utf8s ) {
		if( ( ch & ~utf.mask ) == utf.start ) {
			break;
		}
		size++;
	}
	return size;
}

std::vector<char> to_utf8(const uint32_t& codepoint) {
	const uint32_t byte_count = codepoint_size(codepoint);
	std::vector<char> result{ };

	uint32_t shift = utf8s[0].bits_stored * ( byte_count - 1 );
	result.emplace_back(( codepoint >> shift & utf8s[byte_count].mask ) | utf8s[byte_count].start);
	shift -= utf8s[0].bits_stored;
	for ( uint32_t i = 1; i < byte_count; ++i ) {
		result.emplace_back(( codepoint >> shift & utf8s[0].mask ) | utf8s[0].start);
		shift -= utf8s[0].bits_stored;
	}
	return result;
}

uint32_t to_codepoint(const std::vector<char>& chars) {
	const uint32_t byte_count = utf8_size(chars[0]);
	uint32_t shift = utf8s[0].bits_stored * ( byte_count - 1 );
	uint32_t codepoint = ( chars[0] & utf8s[byte_count].mask ) << shift;

	for ( uint32_t index = 1; index < byte_count; ++index ) {
		shift -= utf8s[0].bits_stored;
		codepoint |= ( chars[index] & utf8s[0].mask ) << shift;
	}
	return codepoint;
}

// The C++ standard library has no Unicode character names.
std::string name_of(uint32_t codepoint) {
	switch ( codepoint ) {
		case 0x0041:  return "LATIN CAPITAL LETTER A";
		case 0x00f6:  return "LATIN SMALL LETTER O WITH DIAERESIS";
		case 0x0416:  return "CYRILLIC CAPITAL LETTER ZHE";
		case 0x20ac:  return "EURO SIGN";
		case 0x1d11e: return "MUSICAL SYMBOL G CLEF";
	}
	return "";
}

int main() {
	const std::vector<uint32_t> tests = { 0x0041, 0x00f6, 0x0416, 0x20ac, 0x1d11e };

	std::cout << "Char  Name                                 Unicode  UTF-8         Decoded" << "\n";

	for ( const uint32_t& test : tests ) {
		const std::vector<char> utf8 = to_utf8(test);
		const uint32_t codepoint = to_codepoint(utf8);
		const std::string text(utf8.begin(), utf8.end());

		std::string hex;
		for ( uint32_t i = 0; i < utf8.size(); ++i ) {
			static const char* digits = "0123456789ABCDEF";
			if ( i > 0 ) hex += ' ';
			hex += digits[( utf8[i] & 0xff ) >> 4];
			hex += digits[utf8[i] & 0x0f];
		}

		const size_t n = test <= 0xFFFF ? 4 : 5;
		const size_t m = codepoint <= 0xFFFF ? 12 : 11;
		std::string name = name_of(test);
		std::string hex_pad = hex;
		hex_pad.resize(m > hex.size() ? m : hex.size(), ' ');
		name.resize(35, ' ');
		std::cout << text << std::string(n - 1, ' ') << "  " << name << "  U+"
			<< std::uppercase << std::hex << std::setw(5) << std::setfill('0') << codepoint
			<< std::setfill(' ') << std::dec << "  " << hex_pad << "  " << text << "\n";
	}
}
