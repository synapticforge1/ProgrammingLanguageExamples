// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to add the SUM column, work in work_cpp/ on a copy of rsc/data.csv and print the result (D82); trim() uses a lambda because std::not1/ptr_fun are gone in C++23; removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
#include <map>
#include <vector>
#include <iostream>
#include <fstream>
#include <utility>
#include <functional>
#include <string>
#include <sstream>
#include <algorithm>
#include <cctype>
#include <filesystem>
#include <chrono>
#include <system_error>
#include <thread>

class CSV
{
public:
    CSV(void) : m_nCols( 0 ), m_nRows( 0 )
    {}

    bool open( const char* filename, char delim = ',' )
    {
        std::ifstream file( filename );
    
        clear();
        if ( file.is_open() )
        {
            open( file, delim );
            return true;
        }

        return false;
    }

    void open( std::istream& istream, char delim = ',' )
    {
        std::string         line;

        clear();
        while ( std::getline( istream, line ) )
        {
            unsigned int nCol = 0;
            std::istringstream    lineStream(line);
            std::string           cell;

            while( std::getline( lineStream, cell, delim ) )
            {
                m_oData[std::make_pair( nCol, m_nRows )] = trim( cell );
                nCol++;
            }
            m_nCols = std::max( m_nCols, nCol );
            m_nRows++;
        }
    }

    bool save( const char* pFile, char delim = ',' )
    {
        std::ofstream ofile( pFile );
        if ( ofile.is_open() )
        {
            save( ofile );
            return true;
        }
        return false;
    }

    void save( std::ostream& ostream, char delim = ',' )
    {
        for ( unsigned int nRow = 0; nRow < m_nRows; nRow++ )
        {
            for ( unsigned int nCol = 0; nCol < m_nCols; nCol++ )
            {
                ostream << trim( m_oData[std::make_pair( nCol, nRow )] );
                if ( (nCol+1) < m_nCols )
                {
                    ostream << delim;
                }
                else
                {
                    ostream << std::endl;
                }
            }
        }
    }

    void clear()
    {
        m_oData.clear();
        m_nRows = m_nCols = 0;
    }

    std::string& operator()( unsigned int nCol, unsigned int nRow )
    {
        m_nCols = std::max( m_nCols, nCol+1 );
        m_nRows = std::max( m_nRows, nRow+1 );
        return m_oData[std::make_pair(nCol, nRow)];
    }

    inline unsigned int GetRows() { return m_nRows; }
    inline unsigned int GetCols() { return m_nCols; }

private:
    // trim string for empty spaces in begining and at the end
    inline std::string &trim(std::string &s) 
    {
        auto notSpace = []( unsigned char c ) { return !std::isspace( c ); };
        s.erase(s.begin(), std::find_if(s.begin(), s.end(), notSpace));
        s.erase(std::find_if(s.rbegin(), s.rend(), notSpace).base(), s.end());
        return s;
    }

private:
    std::map<std::pair<unsigned int, unsigned int>, std::string> m_oData;

    unsigned int    m_nCols;
    unsigned int    m_nRows;
};

namespace fs = std::filesystem;

// Windows can briefly hold a deleted file, so removal retries.
static void remove_work()
{
    for (int i = 0; i < 50; i++) {
        std::error_code ec;
        fs::remove_all("work_cpp", ec);
        if (!fs::exists("work_cpp", ec)) return;
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
    }
    fs::remove_all("work_cpp");
}

int main()
{
    remove_work();
    fs::create_directory("work_cpp");
    fs::copy_file("rsc/data.csv", "work_cpp/data.csv");

    CSV oCSV;

    oCSV.open( "work_cpp/data.csv" );
    unsigned int nCols = oCSV.GetCols();
    unsigned int nRows = oCSV.GetRows();
    oCSV( nCols, 0 ) = "SUM";
    for ( unsigned int nRow = 1; nRow < nRows; nRow++ )
    {
        int sum = 0;
        for ( unsigned int nCol = 0; nCol < nCols; nCol++ )
            sum += std::stoi( oCSV( nCol, nRow ) );
        oCSV( nCols, nRow ) = std::to_string( sum );
    }
    oCSV.save( "work_cpp/data_revised.csv" );

    std::ifstream in( "work_cpp/data_revised.csv" );
    std::string line;
    while ( std::getline( in, line ) )
        std::cout << line << "\n";
    in.close();

    remove_work();
    return 0;
}
