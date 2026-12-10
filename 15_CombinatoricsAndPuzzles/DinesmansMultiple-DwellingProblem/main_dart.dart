// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
  const int floors = 5;
  const int top = floors - 1;
  const int bottom = 0;

  final List<String> names = <String>[
    'Baker',
    'Cooper',
    'Fletcher',
    'Miller',
    'Smith',
  ];
  final List<String> tenants = List<String>.of(names);

  int floorOf(String tenant) {
    final int index = tenants.indexOf(tenant);

    if (index == -1) {
      throw ArgumentError('invalid tenant: $tenant');
    }

    return index;
  }

  bool validArrangement() {
    return tenants[top] != 'Baker' &&
        tenants[bottom] != 'Cooper' &&
        tenants[top] != 'Fletcher' &&
        tenants[bottom] != 'Fletcher' &&
        floorOf('Miller') > floorOf('Cooper') &&
        (floorOf('Fletcher') - floorOf('Smith')).abs() != 1 &&
        (floorOf('Fletcher') - floorOf('Cooper')).abs() != 1;
  }

  tenants.sort();

  do {
    if (validArrangement()) {
      for (final String name in names) {
        print('$name ${floorOf(name) + 1}');
      }
    }
  } while (nextPermutation(tenants));
}

bool nextPermutation(List<String> values) {
  int i = values.length - 2;

  while (i >= 0 && values[i].compareTo(values[i + 1]) >= 0) {
    i--;
  }

  if (i < 0) {
    return false;
  }

  int j = values.length - 1;

  while (values[j].compareTo(values[i]) <= 0) {
    j--;
  }

  final String temporary = values[i];
  values[i] = values[j];
  values[j] = temporary;

  int left = i + 1;
  int right = values.length - 1;

  while (left < right) {
    final String value = values[left];
    values[left] = values[right];
    values[right] = value;

    left++;
    right--;
  }

  return true;
}
