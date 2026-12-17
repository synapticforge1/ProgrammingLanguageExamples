// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cstdint>
#include <cstring>
#include <print>

struct RS232_data
{
  unsigned carrier_detect        : 1;
  unsigned received_data         : 1;
  unsigned transmitted_data      : 1;
  unsigned data_terminal_ready   : 1;
  unsigned signal_ground         : 1;
  unsigned data_set_ready        : 1;
  unsigned request_to_send       : 1;
  unsigned clear_to_send         : 1;
  unsigned ring_indicator        : 1;
};

int main()
{
  RS232_data p{};
  unsigned word = 0;
  p.carrier_detect = 1;
  p.transmitted_data = 1;
  p.ring_indicator = 1;
  std::memcpy(&word, &p, sizeof p < sizeof word ? sizeof p : sizeof word);
  std::println("RS-232 9-pin plug as a C++ bit-field struct of 9 one-bit unsigned fields");
  std::println("size: {} bytes", sizeof p);
  std::println("word: 0x{:04x}", word);
  std::println("CD={} RD={} TD={} DTR={} SG={} DSR={} RTS={} CTS={} RI={}",
               (unsigned)p.carrier_detect, (unsigned)p.received_data, (unsigned)p.transmitted_data,
               (unsigned)p.data_terminal_ready, (unsigned)p.signal_ground, (unsigned)p.data_set_ready,
               (unsigned)p.request_to_send, (unsigned)p.clear_to_send, (unsigned)p.ring_indicator);
  return 0;
}
