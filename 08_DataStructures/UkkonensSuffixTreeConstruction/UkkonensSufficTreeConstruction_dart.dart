import 'dart:math' as math;
import 'dart:core';

class Node {
  int List<Node> int children;
  Node? suffixLink;
  int start;
  int? end;
  int suffixIndex;

  Node(int start, int end) {
    children = List<Node>.filled(128, 0.0);
    suffixLink = null;
    this.start = start;
    this.end = end;
    suffixIndex = -1;
  }
}

String text = '';
Node? root;
Node? lastNewNode;
Node? activeNode;
int activeEdge = -1;
int activeLength = 0;
int remainingSuffixCount = 0;
int leafEnd = -1;
int? rootEnd;
int? splitEnd;
int size = -1;

Node newNode(int start, int? end) {
  Node node = Node(start, end);
  node.children = List<Node?>.filled(128, null);
  node.suffixLink = root;
  node.start = start;
  node.end = end;
  node.suffixIndex = -1;
  return node;
}

int edgeLength(Node? n) {
  if (n == root) {
    return 0;
  }
  return n!.end! - n.start + 1;
}

bool walkDown(Node? currNode) {
  if (activeLength >= edgeLength(currNode)) {
    activeEdge += edgeLength(currNode);
    activeLength -= edgeLength(currNode);
    activeNode = currNode;
    return true;
  }
  return false;
}

void extendSuffixTree(int pos) {
  leafEnd = pos;
  remainingSuffixCount++;
  lastNewNode = null;
  while (remainingSuffixCount > 0) {
    if (activeLength == 0) {
      activeEdge = pos;
    }
    if (activeNode!.children[text.codeUnitAt(activeEdge)] == null) {
      activeNode!.children[text.codeUnitAt(activeEdge)] = newNode(pos, leafEnd);
      if (lastNewNode != null) {
        lastNewNode!.suffixLink = activeNode;
        lastNewNode = null;
      }
    } else {
      Node? next = activeNode!.children[text.codeUnitAt(activeEdge)];
      if (walkDown(next)) {
        continue;
      }
      if (text[next!.start + activeLength] == text[pos]) {
        if (lastNewNode != null && activeNode != root) {
          lastNewNode!.suffixLink = activeNode;
          lastNewNode = null;
        }
        activeLength++;
        break;
      }
      int temp = next.start + activeLength - 1;
      splitEnd = temp;
      Node split = newNode(next.start, splitEnd);
      activeNode!.children[text.codeUnitAt(activeEdge)] = split;
      split.children[text.codeUnitAt(pos)] = newNode(pos, leafEnd);
      next.start += activeLength;
      split.children[text.codeUnitAt(next.start)] = next;
      if (lastNewNode != null) {
        lastNewNode!.suffixLink = split;
      }
      lastNewNode = split;
    }
    remainingSuffixCount--;
    if (activeNode == root && activeLength > 0) {
      activeLength--;
      activeEdge = pos - remainingSuffixCount + 1;
    } else if (activeNode != root) {
      activeNode = activeNode!.suffixLink;
    }
  }
}

void setSuffixIndexByDFS(Node? n, int labelHeight) {
  if (n == null) {
    return;
  }
  if (n.start != -1) {
    n.suffixIndex = -1;
  }

  int leaf = 1;
  for (int i = 0; i < 128; i++) {
    if (n.children[i] != null) {
      leaf = 0;
      setSuffixIndexByDFS(
          n.children[i], labelHeight + edgeLength(n.children[i]));
    }
  }
  if (leaf == 1) {
    n.suffixIndex = size - labelHeight;
  }
}

void buildSuffixTree() {
  size = text.length;
  int temp = -1;
  rootEnd = temp;
  root = newNode(-1, rootEnd);
  activeNode = root;
  for (int i = 0; i < size; i++) {
    extendSuffixTree(i);
  }
  int labelHeight = 0;
  setSuffixIndexByDFS(root, labelHeight);
}

void doTraversal(Node? n, int labelHeight, List<int> maxHeight,
    List<int> substringStartIndex) {
  if (n == null) {
    return;
  }
  if (n.suffixIndex == -1) {
    for (int i = 0; i < 128; i++) {
      if (n.children[i] != null) {
        doTraversal(n.children[i], labelHeight + edgeLength(n.children[i]),
            maxHeight, substringStartIndex);
      }
    }
  } else if (n.suffixIndex > -1 &&
      (maxHeight[0] < labelHeight - edgeLength(n))) {
    maxHeight[0] = labelHeight - edgeLength(n);
    substringStartIndex[0] = n.suffixIndex;
  }
}

void getLongestRepeatedSubstring(String s) {
  List<int> maxHeight = [0];
  List<int> substringStartIndex = [0];
  doTraversal(root, 0, maxHeight, substringStartIndex);

  if (s == '') {
    print('  $text is: ');
  } else {
    print('  $s is: ');
  }
  int k = 0;
  for (; k < maxHeight[0]; k++) {
    print(String.fromCharCode(text.codeUnitAt(k + substringStartIndex[0])));
  }
  if (k == 0) {
    print('No repeated substring');
  }
  print('');
}

double calculatePi() {
  double one = 1;
  double two = 2;
  double four = 4;
  int prec = 325 * 1024;
  double a = 1;
  double g = 0;

  double t = 0;
  double u = 0;
  g = a / (math.sqrt(two));
  double sum = 0;
  double pow = 2;
  while (a != g) {
    t = a + g;
    t = t / two;
    g = math.sqrt(a * g);
    a = t;
    pow = pow * two;
    t = (a * a) - (g * g);
    sum = sum + (t * pow);
  }
  t = a * a;
  t = t * four;
  double pi = t / (one - sum);
  return pi;
}

void main() {
  List<String> tests = [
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
  for (String test in tests) {
    text = test;
    buildSuffixTree();
    getLongestRepeatedSubstring('');
  }
  print('');
  double pi = calculatePi();
  String piStr = pi.toString();
  piStr = piStr.substring(2);
  List<int> numbers = [1000, 10000, 100000];
  int maxChar = 58;
  for (int number in numbers) {
    DateTime start = DateTime.now();
    text = piStr.substring(0, number) + '\$';
    buildSuffixTree();
    getLongestRepeatedSubstring('first $number d.p. of Pi');
    Duration elapsed = DateTime.now().difference(start);
    print('  (this took $elapsed)\n\n');
  }
}
