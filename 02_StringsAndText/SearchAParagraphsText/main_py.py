# Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: the data path uses forward slashes (rsc/Traceback.txt) so it also works in WSL and on Linux.
import os

if __name__=="__main__":
    cwd = os.path.dirname(os.path.abspath(__file__))
    with open(cwd + '/rsc/Traceback.txt', 'r' ) as f:
        rawText = f.read()

    paragraphs = rawText.split( "\n\n" )

    for p in paragraphs:
        if "SystemError" in p:

            index = p.find( "Traceback (most recent call last):" )

            if -1 != index:
                print( p[index:] )
                print( "----------------" )