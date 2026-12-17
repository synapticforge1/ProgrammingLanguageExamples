# Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import sys

i = 5   
r = ord('5') 
f = 5.  
c = 5j  
print("i:", sys.getsizeof(i), "bytes")
print("r:", sys.getsizeof(r), "bytes")
print("f:", sys.getsizeof(f), "bytes")
print("c:", sys.getsizeof(c), "bytes")
iMin = 5
rMin = ord('5')
fMin = 5.
cMin = 5j
print("iMin:", sys.getsizeof(iMin), "bytes")
print("rMin:", sys.getsizeof(rMin), "bytes")
print("fMin:", sys.getsizeof(fMin), "bytes")
print("cMin:", sys.getsizeof(cMin), "bytes")


