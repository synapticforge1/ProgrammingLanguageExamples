// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';
import 'dart:typed_data';

const int leaf = -2; // an end of leaf means "the current leafEnd"

int maxChar = 128;
String text = '';
List<int> codes = [];
int size = 0;

// node arrays; node 0 is the root, so a child slot of 0 means "no child"
late Int32List startA, endA, linkA, sidxA, child;
int nodeCount = 0;

int root = 0;
int lastNewNode = -1;
int activeNode = 0;
int activeEdge = -1;
int activeLength = 0;
int remainingSuffixCount = 0;
int leafEnd = -1;

int newNode(int start, int end) {
  final n = nodeCount++;
  startA[n] = start;
  endA[n] = end;
  linkA[n] = root;
  sidxA[n] = -1;
  return n;
}

int edgeLength(int n) {
  if (n == root) return 0;
  return (endA[n] == leaf ? leafEnd : endA[n]) - startA[n] + 1;
}

bool walkDown(int curr) {
  final len = edgeLength(curr);
  if (activeLength >= len) {
    activeEdge += len;
    activeLength -= len;
    activeNode = curr;
    return true;
  }
  return false;
}

void extendSuffixTree(int pos) {
  final c = codes[pos];
  leafEnd = pos;
  remainingSuffixCount++;
  lastNewNode = -1;
  while (remainingSuffixCount > 0) {
    if (activeLength == 0) activeEdge = pos;
    final idx = activeNode * maxChar + codes[activeEdge];
    if (child[idx] == 0) {
      child[idx] = newNode(pos, leaf);
      if (lastNewNode != -1) {
        linkA[lastNewNode] = activeNode;
        lastNewNode = -1;
      }
    } else {
      final next = child[idx];
      if (walkDown(next)) continue;
      if (codes[startA[next] + activeLength] == c) {
        if (lastNewNode != -1 && activeNode != root) {
          linkA[lastNewNode] = activeNode;
          lastNewNode = -1;
        }
        activeLength++;
        break;
      }
      final split = newNode(startA[next], startA[next] + activeLength - 1);
      child[activeNode * maxChar + codes[activeEdge]] = split;
      child[split * maxChar + c] = newNode(pos, leaf);
      startA[next] += activeLength;
      child[split * maxChar + codes[startA[next]]] = next;
      if (lastNewNode != -1) linkA[lastNewNode] = split;
      lastNewNode = split;
    }
    remainingSuffixCount--;
    if (activeNode == root && activeLength > 0) {
      activeLength--;
      activeEdge = pos - remainingSuffixCount + 1;
    } else if (activeNode != root) {
      activeNode = linkA[activeNode];
    }
  }
}

void setSuffixIndexByDFS(int n, int labelHeight) {
  var isLeaf = true;
  for (var i = 0; i < maxChar; i++) {
    final c = child[n * maxChar + i];
    if (c != 0) {
      isLeaf = false;
      setSuffixIndexByDFS(c, labelHeight + edgeLength(c));
    }
  }
  if (isLeaf) sidxA[n] = size - labelHeight;
}

void buildSuffixTree(String s, int alphabet) {
  text = s;
  codes = s.codeUnits;
  maxChar = alphabet;
  size = s.length;
  final maxNodes = 2 * size + 2;
  startA = Int32List(maxNodes);
  endA = Int32List(maxNodes);
  linkA = Int32List(maxNodes);
  sidxA = Int32List(maxNodes);
  child = Int32List(maxNodes * maxChar);
  nodeCount = 0;
  root = 0;
  root = newNode(-1, -1);
  activeNode = root;
  activeEdge = -1;
  activeLength = 0;
  remainingSuffixCount = 0;
  leafEnd = -1;
  for (var i = 0; i < size; i++) {
    extendSuffixTree(i);
  }
  setSuffixIndexByDFS(root, 0);
}

int maxHeight = 0;
int substringStartIndex = 0;

void doTraversal(int n, int labelHeight) {
  if (sidxA[n] == -1) {
    for (var i = 0; i < maxChar; i++) {
      final c = child[n * maxChar + i];
      if (c != 0) doTraversal(c, labelHeight + edgeLength(c));
    }
  } else if (sidxA[n] > -1 && maxHeight < labelHeight - edgeLength(n)) {
    maxHeight = labelHeight - edgeLength(n);
    substringStartIndex = sidxA[n];
  }
}

void getLongestRepeatedSubstring(String label) {
  maxHeight = 0;
  substringStartIndex = 0;
  doTraversal(root, 0);
  final b = StringBuffer('  ${label.isEmpty ? text : label} is: ');
  if (maxHeight == 0) {
    b.write('No repeated substring');
  } else {
    b.write(text.substring(substringStartIndex, substringStartIndex + maxHeight));
  }
  print(b);
}

void main() {
  const tests = [
    'GEEKSFORGEEKS\$',
    'AAAAAAAAAA\$',
    'ABCDEFG\$',
    'ABABABA\$',
    'ATCGATCGA\$',
    'banana\$',
    'abcpqrabpqpq\$',
    'pqrpqpqabab\$',
  ];
  print('Longest Repeated Substring in:\n');
  for (final t in tests) {
    buildSuffixTree(t, 128);
    getLongestRepeatedSubstring('');
  }
  print('');

  final piStr = File('rsc/piDigits.txt').readAsStringSync().trim();
  for (final number in [1000, 10000, 100000]) {
    final sw = Stopwatch()..start();
    buildSuffixTree(piStr.substring(0, number) + '\$', 58);
    getLongestRepeatedSubstring('first $number d.p. of Pi');
    stderr.writeln('  (this took ${sw.elapsedMilliseconds}ms)');
  }
  print('\nTimings are written to stderr.');
}
