# Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
# Based on the Rosetta Code Python solution (GFDL 1.3), with a demonstration of the layout added. See ATTRIBUTION.md.
from ctypes import Structure, c_int, sizeof

rs232_9pin  = "_0 CD RD TD DTR SG DSR RTS CTS RI".split()
rs232_25pin = ( "_0  PG  TD  RD  RTS CTS DSR SG  CD  pos neg"
                "_11 SCD SCS STD TC  SRD RC"
                "_18 SRS DTR SQD RI DRS XTC" ).split()

class RS232_9pin(Structure):
    _fields_ = [(__, c_int, 1) for __ in rs232_9pin]

	
class RS232_25pin(Structure):
    _fields_ = [(__, c_int, 1) for __ in rs232_25pin]

p = RS232_9pin()
p.CD = p.TD = p.RI = 1
word = int.from_bytes(bytes(p)[:2], "little")
print("RS-232 9-pin plug as a ctypes Structure of one-bit c_int fields (bit 0 is the unused _0)")
print("size:", sizeof(RS232_9pin), "bytes")
print("size of the 25-pin structure:", sizeof(RS232_25pin), "bytes")
print("word: 0x%04x" % word)
print(" ".join("%s=%d" % (n, getattr(p, n) & 1) for n in rs232_9pin[1:]))
