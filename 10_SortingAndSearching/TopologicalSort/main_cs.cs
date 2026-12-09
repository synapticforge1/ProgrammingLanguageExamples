// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
namespace Algorithms
{
    using System;
    using System.Collections.Generic;
    using System.Linq;

    public class TopologicalSorter<ValueType>
    {
        private class Relations
        {
            public int Dependencies = 0;
            public HashSet<ValueType> Dependents = new HashSet<ValueType>();
        }

        private Dictionary<ValueType, Relations> _map = new Dictionary<ValueType, Relations>();

        public void Add(ValueType obj)
        {
            if (!_map.ContainsKey(obj)) _map.Add(obj, new Relations());
        }

        public void Add(ValueType obj, ValueType dependency)
        {
            if (dependency.Equals(obj)) return;

            if (!_map.ContainsKey(dependency)) _map.Add(dependency, new Relations());

            var dependents = _map[dependency].Dependents;

            if (!dependents.Contains(obj))
            {
                dependents.Add(obj);

                if (!_map.ContainsKey(obj)) _map.Add(obj, new Relations());

                ++_map[obj].Dependencies;
            }
        }

        public void Add(ValueType obj, IEnumerable<ValueType> dependencies)
        {
            foreach (var dependency in dependencies) Add(obj, dependency);
        }

        public void Add(ValueType obj, params ValueType[] dependencies)
        {
            Add(obj, dependencies as IEnumerable<ValueType>);
        }

        public Tuple<IEnumerable<ValueType>, IEnumerable<ValueType>> Sort()
        {
            List<ValueType> sorted = new List<ValueType>(), cycled = new List<ValueType>();
            var map = _map.ToDictionary(kvp => kvp.Key, kvp => kvp.Value);

            sorted.AddRange(map.Where(kvp => kvp.Value.Dependencies == 0).Select(kvp => kvp.Key));

            for (int idx = 0; idx < sorted.Count; ++idx) sorted.AddRange(map[sorted[idx]].Dependents.Where(k => --map[k].Dependencies == 0));

            cycled.AddRange(map.Where(kvp => kvp.Value.Dependencies != 0).Select(kvp => kvp.Key));

            return new Tuple<IEnumerable<ValueType>, IEnumerable<ValueType>>(sorted, cycled);
        }

        public void Clear()
        {
            _map.Clear();
        }
    }

}

namespace ExampleApplication
{
    using Algorithms;
    using System;
    using System.Collections.Generic;
    using System.Linq;

    class Program
    {
        static string[] Example(string dw01Extra) => new[]
        {
            "des_system_lib std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee",
            "dw01 ieee dw01 dware gtech " + dw01Extra,
            "dw02 ieee dw02 dware",
            "dw03 std synopsys dware dw03 dw02 dw01 ieee gtech",
            "dw04 dw04 ieee dw01 dware gtech",
            "dw05 dw05 ieee dware",
            "dw06 dw06 ieee dware",
            "dw07 ieee dware",
            "dware ieee dware",
            "gtech ieee gtech",
            "ramlib std ieee",
            "std_cell_lib ieee std_cell_lib",
            "synopsys",
        };

        // null when cycled; otherwise the sorted goals grouped into dependency levels
        static SortedDictionary<int, List<string>> Resolve(string[] lines)
        {
            var resolver = new TopologicalSorter<string>();
            var deps = new Dictionary<string, List<string>>();
            foreach (var line in lines)
            {
                var parts = line.Split(' ', StringSplitOptions.RemoveEmptyEntries);
                resolver.Add(parts[0], parts.Skip(1).ToArray());
                deps[parts[0]] = parts.Skip(1).Where(d => d != parts[0]).ToList();
            }

            var result = resolver.Sort();
            if (result.Item2.Any()) return null;

            // the sorted order is topological, so every dependency already has a level
            var level = new Dictionary<string, int>();
            var byLevel = new SortedDictionary<int, List<string>>();
            foreach (var goal in result.Item1)
            {
                int l = 1;
                if (deps.ContainsKey(goal))
                    foreach (var d in deps[goal]) l = Math.Max(l, level[d] + 1);
                level[goal] = l;
                if (!byLevel.ContainsKey(l)) byLevel[l] = new List<string>();
                byLevel[l].Add(goal);
            }
            return byLevel;
        }

        static void Main(string[] args)
        {
            Console.WriteLine("Compile order, one dependency level per line:");
            foreach (var kv in Resolve(Example("")))
                Console.WriteLine($"{kv.Key}: {string.Join(" ", kv.Value.OrderBy(s => s, StringComparer.Ordinal))}");
            Console.WriteLine("\nWith dw04 added to the dependencies of dw01:");
            Console.WriteLine(Resolve(Example("dw04")) != null ? "orderable" : "unorderable: dependency cycle detected");
        }
    }
}
