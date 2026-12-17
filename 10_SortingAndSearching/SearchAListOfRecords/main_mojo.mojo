# Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


struct City(Copyable, Movable):
    var name: String
    var population: Float64

    def __init__(out self, name: String, population: Float64):
        self.name = name
        self.population = population


def main():
    var cities: List[City] = []
    cities.append(City("Lagos", 21.0))
    cities.append(City("Cairo", 15.2))
    cities.append(City("Kinshasa-Brazzaville", 11.3))
    cities.append(City("Greater Johannesburg", 7.55))
    cities.append(City("Mogadishu", 5.85))
    cities.append(City("Khartoum-Omdurman", 4.98))
    cities.append(City("Dar Es Salaam", 4.7))
    cities.append(City("Alexandria", 4.58))
    cities.append(City("Abidjan", 4.4))
    cities.append(City("Casablanca", 3.98))

    for i in range(len(cities)):
        if cities[i].name == "Dar Es Salaam":
            print(i)
            break

    for i in range(len(cities)):
        if cities[i].population < 5.0:
            print(cities[i].name)
            break

    for i in range(len(cities)):
        if cities[i].name.startswith("A"):
            print(cities[i].population)
            break
