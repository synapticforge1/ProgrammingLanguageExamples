# Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

def build_map(words):
    # Filter empty lines and normalize to lowercase
    words = [w.strip().lower() for w in words if w.strip()]
    buckets = {}
    
    for i, word in enumerate(words):
        for j in range(len(word)):
            pattern = word[:j] + "_" + word[j+1:]
            buckets.setdefault(pattern, []).append(i)
    
    adj_map = [(word, []) for word in words]
    for neighbors in buckets.values():
        for i in neighbors:
            for j in neighbors:
                if i != j:
                    adj_map[i][1].append(j)
    return adj_map

def find_path(words_map, w1, w2):
    all_words = [w[0] for w in words_map]
    if w1 not in all_words: return f"Word '{w1}' not in dictionary."
    if w2 not in all_words: return f"Word '{w2}' not in dictionary."
    
    start_idx = all_words.index(w1)
    end_idx = all_words.index(w2)
    front, done = [start_idx], {start_idx: -1}
    
    while front:
        curr = front.pop(0)
        for n in words_map[curr][1]:
            if n not in done:
                done[n] = curr
                if n == end_idx:
                    res = []
                    while n != -1:
                        res.append(words_map[n][0])
                        n = done[n]
                    return " -> ".join(res[::-1])
                front.append(n)
    return f"{w1} can not be turned into {w2}"

script_dir = os.path.dirname(os.path.abspath(__file__))
dico_path = os.path.join(script_dir, 'rsc', 'unixdict.txt')

if __name__ == "__main__":
    if os.path.exists(dico_path):
        with open(dico_path, 'r') as f:
            raw_words = f.read().splitlines()
        
        word_map = build_map(raw_words)
        
        for t in ('boy man', 'girl lady', 'john jane', 'alien drool', 'child adult'):
            print(find_path(word_map, *t.split()))