// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class Relations<T> {
  int dependencies = 0;
  Set<T> dependents = <T>{};
}

class TopologicalSorter<T> {
  Map<T, Relations<T>> _map = <T, Relations<T>>{};

  void addGoal(T goal) {
    _map.putIfAbsent(goal, () => Relations<T>());
  }

  void addDependency(T goal, T dependency) {
    if (dependency == goal) return;

    var dependencyRelations = _map.putIfAbsent(dependency, () => Relations<T>());
    var goalRelations = _map.putIfAbsent(goal, () => Relations<T>());

    if (!dependencyRelations.dependents.contains(goal)) {
      dependencyRelations.dependents.add(goal);
      goalRelations.dependencies++;
    }
  }

  void addDependencies(T goal, Iterable<T> dependencies) {
    for (var dependency in dependencies) {
      addDependency(goal, dependency);
    }
  }

  void destructiveSort(List<T> sorted, List<T> unsortable) {
    sorted.clear();
    unsortable.clear();

    // Find all goals with no dependencies
    for (var entry in _map.entries) {
      var goal = entry.key;
      var relations = entry.value;
      if (relations.dependencies == 0) {
        sorted.add(goal);
      }
    }

    // Process goals in topological order
    for (int index = 0; index < sorted.length; index++) {
      var currentGoal = sorted[index];
      var currentRelations = _map[currentGoal]!;

      for (var dependentGoal in currentRelations.dependents) {
        var dependentRelations = _map[dependentGoal]!;
        dependentRelations.dependencies--;
        if (dependentRelations.dependencies == 0) {
          sorted.add(dependentGoal);
        }
      }
    }

    // Find cyclic dependencies
    for (var entry in _map.entries) {
      var goal = entry.key;
      var relations = entry.value;
      if (relations.dependencies != 0) {
        unsortable.add(goal);
      }
    }
  }

  void sort(List<T> sorted, List<T> unsortable) {
    var temporary = TopologicalSorter<T>();

    // Deep copy the current state
    for (var entry in _map.entries) {
      var goal = entry.key;
      var relations = entry.value;
      temporary.addGoal(goal);
      temporary._map[goal]!.dependencies = relations.dependencies;
      temporary._map[goal]!.dependents = Set<T>.from(relations.dependents);
    }

    temporary.destructiveSort(sorted, unsortable);
  }

  void clear() {
    _map.clear();
  }
}

// Returns false when the dependencies cannot be ordered; prints the sorted goals
// grouped into dependency levels (each level alphabetical) when show is set.
bool displayResults(String input, bool show) {
  var sorter = TopologicalSorter<String>();
  var sorted = <String>[];
  var unsortable = <String>[];
  var deps = <String, List<String>>{};

  var lines = input.trim().split('\n');
  for (var line in lines) {
    if (line.trim().isEmpty) continue;

    var parts = line.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) continue;

    var goal = parts[0];
    sorter.addGoal(goal);
    deps[goal] = [];

    for (int i = 1; i < parts.length; i++) {
      sorter.addDependency(goal, parts[i]);
      if (parts[i] != goal) deps[goal]!.add(parts[i]);
    }
  }

  sorter.destructiveSort(sorted, unsortable);

  if (unsortable.isNotEmpty) return false;
  if (show) {
    // the sorted order is topological, so every dependency already has a level
    var level = <String, int>{};
    var byLevel = <int, List<String>>{};
    for (var goal in sorted) {
      var l = 1;
      for (var d in deps[goal] ?? <String>[]) {
        if (level[d]! + 1 > l) l = level[d]! + 1;
      }
      level[goal] = l;
      byLevel.putIfAbsent(l, () => []).add(goal);
    }
    for (var l in (byLevel.keys.toList()..sort())) {
      print('$l: ${(byLevel[l]!..sort()).join(' ')}');
    }
  }
  return true;
}

String example(String dw01Extra) => '''des_system_lib   std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee
dw01             ieee dw01 dware gtech $dw01Extra
dw02             ieee dw02 dware
dw03             std synopsys dware dw03 dw02 dw01 ieee gtech
dw04             dw04 ieee dw01 dware gtech
dw05             dw05 ieee dware
dw06             dw06 ieee dware
dw07             ieee dware
dware            ieee dware
gtech            ieee gtech
ramlib           std ieee
std_cell_lib     ieee std_cell_lib
synopsys''';

void main() {
  print('Compile order, one dependency level per line:');
  displayResults(example(''), true);
  print('\nWith dw04 added to the dependencies of dw01:');
  print(displayResults(example('dw04'), false) ? 'orderable' : 'unorderable: dependency cycle detected');
}
