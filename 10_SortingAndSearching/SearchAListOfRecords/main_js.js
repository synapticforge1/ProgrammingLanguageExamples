// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// find :: (a -> Bool) -> [a] -> Maybe a
function find(f, xs) {
    for (var i = 0, lng = xs.length; i < lng; i++) {
        if (f(xs[i])) return xs[i];
    }
    return undefined;
}

// findIndex :: (a -> Bool) -> [a] -> Maybe Int
function findIndex(f, xs) {
    for (var i = 0, lng = xs.length; i < lng; i++) {
        if (f(xs[i])) return i;
    }
    return undefined;
}

var lst = [
  { "name": "Lagos",                "population": 21.0  },
  { "name": "Cairo",                "population": 15.2  },
  { "name": "Kinshasa-Brazzaville", "population": 11.3  },
  { "name": "Greater Johannesburg", "population":  7.55 },
  { "name": "Mogadishu",            "population":  5.85 },
  { "name": "Khartoum-Omdurman",    "population":  4.98 },
  { "name": "Dar Es Salaam",        "population":  4.7  },
  { "name": "Alexandria",           "population":  4.58 },
  { "name": "Abidjan",              "population":  4.4  },
  { "name": "Casablanca",           "population":  3.98 }
];

console.log(findIndex(function (x) {
    return x.name === 'Dar Es Salaam';
}, lst));

console.log(find(function (x) {
        return x.population < 5;
    }, lst)
    .name);

console.log(find(function (x) {
        return x.name.charAt(0) === 'A';
    }, lst)
    .population);
