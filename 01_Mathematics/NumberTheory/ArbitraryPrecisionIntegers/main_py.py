import sys

if __name__ == '__main__':
    sys.set_int_max_str_digits(0)
    y = str(5**4**3**2)
    print ('5**4**3**2 = {}...{} and has {} digits'.format(y[:20], y[-20:], len(y)))