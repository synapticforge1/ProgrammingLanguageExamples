String doChao(String msg, String lalpha, String ralpha, int en, int show) {
  msg = correctCase(msg);
  String out = "";

  if (show == true) {
    print("=" * 54);
    print(" " * 10 + "left:" + " " * 21 + "right: ");
    print("=" * 54);
    print("$lalpha $ralpha\n");}

  for (int i = 0; i < msg.length; i++) {String L = msg[i];
    if (en == true) {
      List<String> result = rotateWheels(lalpha, ralpha, L); lalpha = result[0]; ralpha = result[1];
      out += lalpha[0];
    } else {
      List<String> result = rotateWheels(ralpha, lalpha, L); ralpha = result[0]; lalpha = result[1];
      out += ralpha[0];}

    List<String> scrambled = scrambleWheels(lalpha, ralpha); lalpha = scrambled[0]; ralpha = scrambled[1];

    if (show == true) {
      print("$lalpha $ralpha");}}
  return out;}

String correctCase(String string) {
  return string.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');}
//
//
//

String permu(String alp, int num) {
  return alp.substring(num) + alp.substring(0, num).split('').reversed.join();}

List<String> rotateWheels(String lalph, String ralph, String key) {
  int newin = ralph.indexOf(key);
  return [permu(lalph, newin), permu(ralph, newin)];}

List<String> scrambleWheels(String lalph, String ralph) {
  List<String> lalphList = lalph.split('');
  lalph = "${lalphList[0]}${lalphList.sublist(2, 14).join()}${lalphList[1]}${lalphList.sublist(14).join()}";

  List<String> ralphList = ralph.split('');
  ralph = "${ralphList.sublist(1, 3).join()}${ralphList.sublist(4, 15).join()}${ralphList[3]}${ralphList.sublist(15).join()}${ralphList[0]}";

  return [lalph, ralph];}

void main() {
  String lalpha = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
  String ralpha = "PTLNBQDEOYSFAVZKGJRIHWXUMC";
  String msg = "WELLDONEISBETTERTHANWELLSAID";
  print("L: $lalpha");
  print("R: $ralpha");
  print("I: $msg");
  print("O: ${doChao(msg, lalpha, ralpha, 1, 0)}\n");
  doChao(msg, lalpha, ralpha, 1, 1);}