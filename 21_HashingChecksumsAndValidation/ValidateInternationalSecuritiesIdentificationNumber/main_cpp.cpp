// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <regex>
#include <sstream>
#include <string>

bool CheckFormat(const std::string& isin)
{
  std::regex isinRegEpx(R"([A-Z]{2}[A-Z0-9]{9}[0-9])");
  std::smatch match;
  return std::regex_match(isin, match, isinRegEpx);
}

std::string CodeISIN(const std::string& isin)
{
  std::string coded;
  int offset = 'A' - 10;
  for (auto ch : isin)
  {
    if (ch >= 'A' && ch <= 'Z')
    {
      std::stringstream ss;
      ss << static_cast<int>(ch) - offset;
      coded += ss.str();
    }
    else
    {
      coded.push_back(ch);
    }
  }

  return coded;
}

// The RC page calls luhn() from the Luhn test task; written out here so the file runs by itself.
bool luhn(const std::string& number)
{
  int sum = 0;
  bool dbl = false;
  for (auto it = number.rbegin(); it != number.rend(); ++it)
  {
    int d = *it - '0';
    if (dbl)
    {
      d *= 2;
      if (d > 9) d -= 9;
    }
    sum += d;
    dbl = !dbl;
  }
  return sum % 10 == 0;
}

bool CkeckISIN(const std::string& isin)
{
  if (!CheckFormat(isin))
    return false;

  std::string coded = CodeISIN(isin);
  return luhn(coded);
}

int main()
{
  std::string isins[] = { "US0378331005", "US0373831005", "U50378331005",
              "US03378331005", "AU0000XVGZA3", "AU0000VXGZA3",
              "FR0000988040" };
  std::cout << "[";
  bool first = true;
  for (const auto& isin : isins)
  {
    if (!first) std::cout << ", ";
    first = false;
    std::cout << (CkeckISIN(isin) ? "True" : "False");
  }
  std::cout << "]" << std::endl;
  return 0;
}
