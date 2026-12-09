# Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The random numbers are replaced by one fixed table so the output is deterministic.
FIXED = iter([4821, 7305, 1962, 9140, 2577, 6038, 3316, 8891, 5724,
              7059, 1483, 9276, 2648, 6512, 3897])

def rand9999():
    return next(FIXED)

def tag(attr='', **kwargs):
    for tag, txt in kwargs.items():
        return '<{tag}{attr}>{txt}</{tag}>'.format(**locals())

if __name__ == '__main__':
    header = tag(tr=''.join(tag(th=txt) for txt in ',X,Y,Z'.split(','))) + '\n'
    rows = '\n'.join(tag(tr=tag(' style="font-weight: bold;"', td=i)
                                    + ''.join(tag(td=rand9999())
                                              for j in range(3)))
                     for i in range(1, 6))
    table = tag(table='\n' + header + rows + '\n')
    print(table)