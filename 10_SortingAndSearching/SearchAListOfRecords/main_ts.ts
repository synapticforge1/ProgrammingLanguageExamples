// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
interface City {
  name: string;
  population: number;
}

// @ts-ignore
if (import.meta.main) {
  const cities: City[] = [
    { name: "Lagos",                population: 21.0  },
    { name: "Cairo",                population: 15.2  },
    { name: "Kinshasa-Brazzaville", population: 11.3  },
    { name: "Greater Johannesburg", population:  7.55 },
    { name: "Mogadishu",            population:  5.85 },
    { name: "Khartoum-Omdurman",    population:  4.98 },
    { name: "Dar Es Salaam",        population:  4.7  },
    { name: "Alexandria",           population:  4.58 },
    { name: "Abidjan",              population:  4.4  },
    { name: "Casablanca",           population:  3.98 }
  ];

  // 1. Index of "Dar Es Salaam"
  console.log(cities.findIndex(city => city.name === "Dar Es Salaam"));
  // 2. First city name with population < 5
  console.log(cities.find(city => city.population < 5)?.name);
  // 3. First population for city starting with 'A'
  console.log(cities.find(city => city.name.startsWith('A'))?.population);
}
