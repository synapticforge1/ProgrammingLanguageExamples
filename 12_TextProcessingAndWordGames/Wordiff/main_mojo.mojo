# Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

from std.collections import Dict

# Interactive game, run with a fixed script so the output is the same every time: the players'
# lines and the moves come from SCRIPTED_INPUT instead of the keyboard, and the start word is fixed.
comptime START_WORD = "boat"


def scripted_input() -> List[String]:
    return ["alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty"]


def is_lower_word(s: String) -> Bool:
    # same as the regexp ^[a-z]{3,}$
    var n = 0
    for b in s.as_bytes():
        if b < 97 or b > 122:
            return False
        n += 1
    return n >= 3


def load_dictionary(fname: String) raises -> Dict[String, Bool]:
    var dic = Dict[String, Bool]()
    var text: String
    with open(fname, "r") as f:
        text = f.read()
    for line in text.split("\n"):
        var w = String(line.strip()).lower()
        if is_lower_word(w):
            dic[w] = True
    return dic^


def contains(xs: List[String], w: String) -> Bool:
    for x in xs:
        if x == w:
            return True
    return False


def is_wordiff_removal(word: String, prev: String, comment: Bool) -> Bool:
    var pb = prev.as_bytes()
    var wb = word.as_bytes()
    var ans = False
    for i in range(len(pb)):
        # prev with letter i removed
        var same = len(pb) - 1 == len(wb)
        if same:
            for j in range(len(wb)):
                var k = j if j < i else j + 1
                if wb[j] != pb[k]:
                    same = False
                    break
        if same:
            ans = True
            break
    if not ans and comment:
        print("Word is not derived by removal of one letter.")
    return ans


def is_wordiff_insertion(word: String, prev: String, comment: Bool) -> Bool:
    var pb = prev.as_bytes()
    var wb = word.as_bytes()
    # multiset difference word - prev (letters a-z only)
    var counts = List[Int](length=26, fill=0)
    for b in wb:
        counts[Int(b) - 97] += 1
    for b in pb:
        counts[Int(b) - 97] -= 1
    var total = 0
    var insert = -1
    for c in range(26):
        if counts[c] > 0:
            total += counts[c]
            if insert < 0:
                insert = c
    if total != 1:
        if comment:
            print("More than one character insertion difference.")
        return False
    var ans = False
    for i in range(len(pb) + 1):
        # prev with the inserted letter placed before position i
        var same = len(wb) == len(pb) + 1
        if same:
            for j in range(len(wb)):
                var expect: Int
                if j < i:
                    expect = Int(pb[j])
                elif j == i:
                    expect = insert + 97
                else:
                    expect = Int(pb[j - 1])
                if Int(wb[j]) != expect:
                    same = False
                    break
        if same:
            ans = True
            break
    if not ans and comment:
        print("Word is not derived by insertion of one letter.")
    return ans


def is_wordiff_change(word: String, prev: String, comment: Bool) -> Bool:
    var pb = prev.as_bytes()
    var wb = word.as_bytes()
    var diffcount = 0
    for i in range(min(len(wb), len(pb))):
        if wb[i] != pb[i]:
            diffcount += 1
    if diffcount != 1:
        if comment:
            print("More or less than exactly one character changed.")
        return False
    return True


def is_wordiff(
    wordiffs: List[String], word: String, dic: Dict[String, Bool], comment: Bool
) -> Bool:
    if word not in dic:
        if comment:
            print("That word is not in my dictionary")
        return False
    if contains(wordiffs, word):
        if comment:
            print("That word was already used.")
        return False
    var prev = wordiffs[len(wordiffs) - 1]
    var lw = word.byte_length()
    var lp = prev.byte_length()
    if lw < lp:
        return is_wordiff_removal(word, prev, comment)
    elif lw > lp:
        return is_wordiff_insertion(word, prev, comment)
    return is_wordiff_change(word, prev, comment)


def main() raises:
    print("--- WELCOME TO WORDIFF ---")
    print("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.")
    print("Example: CAT -> COAT -> BOAT -> BOT")
    print("-" * 26)

    print("Initializing dictionary...")
    var dic = load_dictionary("rsc/words.txt")
    if len(dic) == 0:
        print("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.")
        return

    var start = String(START_WORD)
    var length = start.byte_length()
    if start not in dic or (length != 3 and length != 4):
        raise Error("bad start word")
    var wordiffs: List[String] = [start]

    var script = scripted_input()
    var pos = 0

    # get_players
    var prompt = "Space separated list of contestants (leave empty for single player): "
    var line = script[pos]
    pos += 1
    print(prompt + line)
    var players: List[String] = []
    for n in line.strip().split():
        var s = String(n)
        var first = String(s[byte=0:1]).upper()
        var rest = String(s[byte=1:]).lower()
        players.append(first + rest)
    if len(players) == 0:
        players.append("User")

    print("\nStarting word:", start)

    var turn = 0
    while True:
        var name = players[turn % len(players)]
        turn += 1
        var current_prev = wordiffs[len(wordiffs) - 1]
        var p = name + " (" + current_prev + "): "
        var raw = script[pos]
        pos += 1
        print(p + raw)
        var word = String(raw.strip()).lower()

        if is_wordiff(wordiffs, word, dic, True):
            wordiffs.append(word)
        else:
            print("\nGAME OVER " + name + "!")
            var all_words: List[String] = []
            for k in dic.keys():
                all_words.append(k)
            sort(all_words)
            var suggestions: List[String] = []
            for w in all_words:
                if contains(wordiffs, w):
                    continue
                if is_wordiff(wordiffs, w, dic, False):
                    suggestions.append(w)
                    if len(suggestions) == 10:
                        break
            if len(suggestions) > 0:
                print("You could have used:", ", ".join(suggestions))
            break
