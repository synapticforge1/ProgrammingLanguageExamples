import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  var url = Uri.parse('http://rosettacode.org/favicon.ico');
  var response = await http.get(url);
  if (response.statusCode == 200) {
    print(base64Encode(response.bodyBytes));
  } else {
    print('Request failed with status: ${response.statusCode}.');
  }
}
