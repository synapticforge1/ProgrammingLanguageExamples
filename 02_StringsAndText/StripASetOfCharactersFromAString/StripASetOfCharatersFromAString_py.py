#import translate
def stripchars(s, chars):
    return s.translate({ord(i): None for i in chars})
 
print(stripchars("She was a soul stripper. She took my heart!", "aei"))
#'Sh ws  soul strppr. Sh took my hrt!'