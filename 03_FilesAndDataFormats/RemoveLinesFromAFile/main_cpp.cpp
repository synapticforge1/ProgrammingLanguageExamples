// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC main (command-line arguments) became main below: it copies rsc/input_original.txt into a fresh work_cpp/ folder (D82), prints, calls deleteLines(file, 2, 3), prints again and cleans up. Retries removal (Windows can briefly hold a deleted file). The read loop is `while ( getline( infile , line ) )`: the RC `while ( infile )` loop pushed the last line twice for a file without a final newline.
#include <filesystem>
#include <fstream>
#include <iostream>
#include <string>
#include <cstdlib>
#include <list>
#include <thread>
#include <chrono>

void deleteLines( const std::string & , int , int ) ;

void printFile( const std::string & name , const std::string & filename , const std::string & message ) {
   std::ifstream in( filename.c_str( ) ) ;
   if ( ! in.is_open( ) ) {
      std::cout << name << " does not exist\n" ;
      return ;
   }
   std::cout << "\nContents of " << name << " " << message << ":\n" ;
   std::string line ;
   while ( getline( in , line ) ) {
      while ( ! line.empty( ) && ( line.back( ) == '\r' || line.back( ) == ' ' ) )
         line.pop_back( ) ;
      std::cout << line << "\n" ;
   }
}

// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
void removeWork( ) {
   std::error_code ec ;
   for ( int i = 0 ; i < 50 ; i++ ) {
      std::filesystem::remove_all( "work_cpp" , ec ) ;
      if ( ! std::filesystem::exists( "work_cpp" ) ) return ;
      std::this_thread::sleep_for( std::chrono::milliseconds( 20 ) ) ;
   }
   std::cerr << "cannot remove work_cpp\n" ;
   std::exit( 1 ) ;
}

int main( ) {
   namespace fs = std::filesystem ;
   std::string filename( "work_cpp/input.txt" ) ;
   removeWork( ) ;
   fs::create_directories( "work_cpp" ) ;
   fs::copy_file( "rsc/input_original.txt" , filename ) ;
   int startfrom = 2 ;
   int howmany = 3 ;
   printFile( "input.txt" , filename , "before removal" ) ;
   deleteLines ( filename , startfrom , howmany ) ;
   printFile( "input.txt" , filename , "after removal of 3 lines starting from the second" ) ;
   removeWork( ) ;
   return 0 ;
}

void deleteLines( const std::string & filename , int start , int skip ) {
   std::ifstream infile( filename.c_str( ) , std::ios::in ) ;
   if ( infile.is_open( ) ) {
      std::string line ;
      std::list<std::string> filelines ;
      while ( getline( infile , line ) )
	 filelines.push_back( line ) ;
      infile.close( ) ;
      if ( start > filelines.size( ) ) {
	 std::cerr << "Error! Starting to delete lines past the end of the file!\n" ;
	 return ;
      }
      if ( ( start + skip ) > filelines.size( ) ) {
	 std::cerr << "Error! Trying to delete lines past the end of the file!\n" ;
	 return ;
      }
      std::list<std::string>::iterator deletebegin = filelines.begin( ) , deleteend ;
      for ( int i = 1 ; i < start ; i++ )
	 deletebegin++ ;
      deleteend = deletebegin ;
      for( int i = 0 ; i < skip ; i++ )
	 deleteend++ ;
      filelines.erase( deletebegin , deleteend ) ;
      std::ofstream outfile( filename.c_str( ) , std::ios::out | std::ios::trunc ) ;
      if ( outfile.is_open( ) ) {
	 for ( std::list<std::string>::const_iterator sli = filelines.begin( ) ;
	       sli != filelines.end( ) ; sli++ )
	    outfile << *sli << "\n" ;
      }
      outfile.close( ) ;
   }
   else {
      std::cerr << "Error! Could not find file " << filename << " !\n" ;
      return ;
   }
}
