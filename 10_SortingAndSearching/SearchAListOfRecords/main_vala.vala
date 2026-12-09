// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    string[] names = {"Lagos", "Cairo", "Kinshasa-Brazzaville", "Greater Johannesburg", "Mogadishu",
                      "Khartoum-Omdurman", "Dar Es Salaam", "Alexandria", "Abidjan", "Casablanca"};
    double[] pops = {21.0, 15.2, 11.3, 7.55, 5.85, 4.98, 4.7, 4.58, 4.4, 3.98};
    for (int i = 0; i < names.length; i++)
        if (names[i] == "Dar Es Salaam") { print("%d\n", i); break; }
    for (int i = 0; i < names.length; i++)
        if (pops[i] < 5) { print("%s\n", names[i]); break; }
    for (int i = 0; i < names.length; i++)
        if (names[i].has_prefix("A")) { print("%g\n", pops[i]); break; }
}
