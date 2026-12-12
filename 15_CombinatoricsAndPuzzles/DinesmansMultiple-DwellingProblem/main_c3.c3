// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module dinesman;
import std::io;

const int N_FLOORS = 5;
const int TOP = N_FLOORS - 1;
const int BAKER = 0;
const int COOPER = 1;
const int FLETCHER = 2;
const int MILLER = 3;
const int SMITH = 4;

String[5] names = { "Baker", "Cooper", "Fletcher", "Miller", "Smith" };
int[5] solution;
bool[5] occupied;

fn int iabs(int x) => x < 0 ? -x : x;

fn bool check(int[] s)
{
    if (s[BAKER] == TOP) return false;
    if (s[COOPER] == 0) return false;
    if (s[FLETCHER] == 0 || s[FLETCHER] == TOP) return false;
    if (s[MILLER] <= s[COOPER]) return false;
    if (iabs(s[SMITH] - s[FLETCHER]) == 1) return false;
    if (iabs(s[COOPER] - s[FLETCHER]) == 1) return false;
    return true;
}

fn bool solve(int person)
{
    if (person == N_FLOORS)
    {
        if (!check(&solution)) return false;
        for (int i = 0; i < N_FLOORS; i++)
        {
            io::printfn("%s %d", names[i], solution[i] + 1);
        }
        return true;
    }
    for (int i = 0; i < N_FLOORS; i++)
    {
        if (occupied[i]) continue;
        solution[person] = i;
        occupied[i] = true;
        if (solve(person + 1)) return true;
        occupied[i] = false;
    }
    return false;
}

fn void main()
{
    if (!solve(0)) io::printn("Nobody lives anywhere");
}
