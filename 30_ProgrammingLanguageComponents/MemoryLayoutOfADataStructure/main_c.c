// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Based on the Rosetta Code C solution (GFDL 1.3), with a main added to show the layout. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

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

int main(void)
{
  struct RS232_data p;
  unsigned word = 0;
  memset(&p, 0, sizeof p);
  p.carrier_detect = 1;
  p.transmitted_data = 1;
  p.ring_indicator = 1;
  memcpy(&word, &p, sizeof p < sizeof word ? sizeof p : sizeof word);
  printf("RS-232 9-pin plug as a C bit-field struct of 9 one-bit unsigned fields\n");
  printf("size: %zu bytes\n", sizeof p);
  printf("word: 0x%04x\n", word);
  printf("CD=%u RD=%u TD=%u DTR=%u SG=%u DSR=%u RTS=%u CTS=%u RI=%u\n",
         p.carrier_detect, p.received_data, p.transmitted_data, p.data_terminal_ready,
         p.signal_ground, p.data_set_ready, p.request_to_send, p.clear_to_send, p.ring_indicator);
  return 0;
}
