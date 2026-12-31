// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output (patients in input order). See ATTRIBUTION.md.
#include <algorithm>
#include <optional>
#include <print>
#include <ranges>
#include <string>
#include <vector>

using namespace std;

struct Patient
{
    string ID;
    string LastName;
};

struct Visit
{
    string PatientID;
    string Date;
    optional<double> Score;
};

int main(void)
{
    auto patients = vector<Patient> {
        {"1001", "Hopper"},
        {"4004", "Wirth"},
        {"3003", "Kemeny"},
        {"2002", "Gosling"},
        {"5005", "Kurtz"}};

    auto visits = vector<Visit> {
        {"2002", "2020-09-10", 6.8},
        {"1001", "2020-09-17", 5.5},
        {"4004", "2020-09-24", 8.4},
        {"2002", "2020-10-08", {}},
        {"1001", ""          , 6.6},
        {"3003", "2020-11-12", {}},
        {"4004", "2020-11-05", 7.0},
        {"1001", "2020-11-19", 5.3}};

    for(const auto& patient : patients)
    {
        // loop over all of the patients and determine the fields
        string lastVisit;
        double sum = 0;
        int numScores = 0;

        // use C++20 ranges to filter the visits by patients
        auto patientFilter = [&patient](const Visit &v){return v.PatientID == patient.ID;};
        for(const auto& visit : visits | views::filter( patientFilter ))
        {
            if(visit.Score)
            {
                sum += *visit.Score;
                numScores++;
            }
            lastVisit = max(lastVisit, visit.Date);
        }

        // format the output
        print("Patient ID: {}, Last Name: {}, ", patient.ID, patient.LastName);
        print("Max Visit Date: {}, ", lastVisit.empty() ? "None" : lastVisit);
        print("Sum Score: {:.1f}, Mean Score: ", sum);
        if(numScores > 0) println("{:.1f}", sum / numScores);
        else println("nan");
    }
}
