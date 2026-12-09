# Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
if __name__=="__main__":
    cities = [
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
    ]

    def first(query):
        return next(query, None)

    print(
        first(index for index, city in enumerate(cities)
            if city['name'] == "Dar Es Salaam"),
        first(city['name'] for city in cities if city['population'] < 5),
        first(city['population'] for city in cities if city['name'][0] == 'A'),
        sep='\n')