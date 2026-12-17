// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Based on the Rosetta Code D solution (GFDL 1.3), with a main added to show the layout. See ATTRIBUTION.md.
// The RC bitfields branch for little-endian lists the fields in reverse, so carrier_detect is the top bit of the word.
import std.bitmanip;
import std.stdio;
import std.system;

struct RS232_data {
    static if (std.system.endian == std.system.Endian.bigEndian) {
        mixin(bitfields!(bool, "carrier_detect",      1,
                         bool, "received_data",       1,
                         bool, "transmitted_data",    1,
                         bool, "data_terminal_ready", 1,
                         bool, "signal_ground",       1,
                         bool, "data_set_ready",      1,
                         bool, "request_to_send",     1,
                         bool, "clear_to_send",       1,
                         bool, "ring_indicator",      1,
                         bool, "",                    7));
    } else {
        mixin(bitfields!(bool, "",                    7,
                         bool, "ring_indicator",      1,
                         bool, "clear_to_send",       1,
                         bool, "request_to_send",     1,
                         bool, "data_set_ready",      1,
                         bool, "signal_ground",       1,
                         bool, "data_terminal_ready", 1,
                         bool, "transmitted_data",    1,
                         bool, "received_data",       1,
                         bool, "carrier_detect",      1));
    }

    static assert(RS232_data.sizeof == 2);
}

void main() {
    RS232_data p;
    p.carrier_detect = true;
    p.transmitted_data = true;
    p.ring_indicator = true;
    ushort word = *cast(ushort*)&p;
    writeln("RS-232 9-pin plug as a D std.bitmanip bitfields struct");
    writefln("size: %d bytes", RS232_data.sizeof);
    writefln("word: 0x%04x", word);
    writefln("CD=%d RD=%d TD=%d DTR=%d SG=%d DSR=%d RTS=%d CTS=%d RI=%d",
             p.carrier_detect, p.received_data, p.transmitted_data, p.data_terminal_ready,
             p.signal_ground, p.data_set_ready, p.request_to_send, p.clear_to_send, p.ring_indicator);
}
