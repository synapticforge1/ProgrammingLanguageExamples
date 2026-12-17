// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and binning. See ATTRIBUTION.md.
#include <algorithm>
#include <cstdio>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

class Sparkline {
    public:
        Sparkline(std::vector<std::string> &cs) : charset( cs ){
        }
        virtual ~Sparkline(){
        }

        void print(std::string spark){
            const char *delim = ", ";
            std::vector<double> data;
            // Get first non-delimiter
            std::string::size_type last = spark.find_first_not_of(delim, 0);
            // Get end of token
            std::string::size_type pos = spark.find_first_of(delim, last);

            while( pos != std::string::npos || last != std::string::npos ){
                std::string tok = spark.substr(last, pos-last);
                // Convert to number:
                std::stringstream ss(tok);
                double entry;
                ss >> entry;

                data.push_back( entry );

                last = spark.find_first_not_of(delim, pos);
                pos = spark.find_first_of(delim, last);
            }

            // Get range of dataset
            double min = *std::min_element( data.begin(), data.end() );
            double max = *std::max_element( data.begin(), data.end() );

            std::printf("\nNumbers: %s\n  min: %f; max: %f\n  ", spark.c_str(), min, max);

            std::vector<double>::const_iterator it;
            for(it = data.begin(); it != data.end(); it++){
                int v = (int)( ( (*it) - min ) / (max - min) * charset.size() );
                if (v > (int)charset.size() - 1) v = charset.size() - 1;
                std::cout<<charset[ v ];
            }
            std::cout<<std::endl;
        }
    private:
        std::vector<std::string> &charset;
};

int main( int argc, char **argv ){
    std::vector<std::string> charset = {"▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"};

    Sparkline sl(charset);

    sl.print("0 0 1 1");
    sl.print(" 0 1 19 20");
    sl.print(" 0 999 4000 4999 7000 7999");
    sl.print("1 2 3 4 5 6 7 8 7 6 5 4 3 2 1");
    sl.print("1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ");

    return 0;
}
