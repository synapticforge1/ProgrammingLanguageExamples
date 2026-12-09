import 'dart:io';
import 'dart:convert';

void main() async {
  var url = Uri.parse('http://wiki.puzzlers.org/pub/wordlists/unixdict.txt');
  var httpClient = HttpClient();
  var request = await httpClient.getUrl(url);
  var response = await request.close();
  var words = await response.transform(utf8.decoder).toList();
  var anagram = <List<String>, List<String>>{};
  for (var word in words) {
    var sortedWord = word.split('').toList().sort();
    anagram.putIfAbsent(sortedWord, () => []).add(word);
  }
  var count = anagram.values.map((ana) => ana.length).reduce((a, b) => a > b ? a : b);
  for (var ana in anagram.values) {
    if (ana.length >= count) {
      print(ana);
    }
  }
}


