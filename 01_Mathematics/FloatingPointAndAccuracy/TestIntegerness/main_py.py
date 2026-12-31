# Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def isint(f): 
    return complex(f).imag == 0 and complex(f).real.is_integer()

if __name__=="__main__":
    print([isint(f) for f in (1.0, 2, (3.0+0.0j), 4.1, (3+4j), (5.6+0j))])      # [True, True, True, False, False, False]

    # Test cases
    print(isint(25.000000))        # True
    print(isint(24.999999))        # False
    print(isint(25.000100))        # False
    print(isint(-2.1e120))         # True
    print(isint(-5e-2))            # False
    print(isint(float('nan')))     # False
    print(isint(float('inf')))     # False
    print(isint(5.0+0.0j))         # True
    print(isint(5-5j))