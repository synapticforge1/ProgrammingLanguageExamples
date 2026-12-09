import 'dart:collection';

void main() {
  var olympicMedals = HashMap<String, Tuple3<int, int, int>>();
  olympicMedals['United States'] = Tuple3(1072, 859, 749);
  olympicMedals['Soviet Union'] = Tuple3(473, 376, 355);
  olympicMedals['Great Britain'] = Tuple3(246, 276, 284);
  olympicMedals['Germany'] = Tuple3(252, 260, 270);
  olympicMedals.forEach((country, medals) {
    print(
        '$country has had ${medals.item1} gold medals, ${medals.item2} silver medals, and ${medals.item3} bronze medals');
  });
}

class Tuple3<T1, T2, T3> {
  final T1 item1;
  final T2 item2;
  final T3 item3;

  Tuple3(this.item1, this.item2, this.item3);
}
