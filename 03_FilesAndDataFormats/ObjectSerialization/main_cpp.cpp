// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for toolchain reasons: Boost.Serialization is not installed, so each class writes and reads its own fields by hand (tag byte, 32-bit length, name). See ATTRIBUTION.md.
// Works in work_cpp/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
#include <chrono>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <memory>
#include <string>
#include <system_error>
#include <thread>
#include <vector>

namespace fs = std::filesystem;

class Entity {
public:
   Entity( ) : name( "Entity" ) { }

   virtual void print( ) {
      std::cout << name << '\n' ;
   }

   virtual char tag( ) const { return 0 ; }

   // write: tag byte, then 32-bit little-endian length and the name
   void save( std::ostream &os ) const {
      uint32_t n = name.size( ) ;
      char head[5] = { tag( ), char( n ), char( n >> 8 ), char( n >> 16 ), char( n >> 24 ) } ;
      os.write( head , 5 ) ;
      os.write( name.data( ) , n ) ;
   }

   void load( std::istream &is ) {
      char head[5] ;
      is.read( head , 5 ) ;
      uint32_t n = uint8_t( head[1] ) | uint8_t( head[2] ) << 8 | uint8_t( head[3] ) << 16 | uint32_t( uint8_t( head[4] ) ) << 24 ;
      name.resize( n ) ;
      is.read( name.data( ) , n ) ;
   }

   virtual ~Entity( ) { }
protected :
   std::string name ;
} ;

class Person : public Entity {
public :
   Person( ) { name = "Cletus" ; }
   virtual char tag( ) const { return 1 ; }
} ;

// Windows can briefly hold a deleted file, so removal retries.
static void remove_work() {
    for (int i = 0; i < 50; i++) {
        std::error_code ec;
        fs::remove_all("work_cpp", ec);
        if (!fs::exists("work_cpp", ec)) return;
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
    }
}

int main( ) {
   Person instance1 ;
   instance1.print( ) ;

   Entity instance2 ;
   instance2.print( ) ;

   remove_work( ) ;
   fs::create_directory( "work_cpp" ) ;

   // Serialize
   {
      std::ofstream target( "work_cpp/objects.dat" , std::ios::binary ) ;
      instance1.save( target ) ;
      instance2.save( target ) ;
   }
   std::cout << "Serialized...\n" ;

   // Unserialize: the tag byte decides the class
   std::vector<std::unique_ptr<Entity>> loaded ;
   {
      std::ifstream source( "work_cpp/objects.dat" , std::ios::binary ) ;
      for ( int i = 0 ; i < 2 ; i++ ) {
         std::unique_ptr<Entity> e ;
         if ( source.peek( ) == 1 ) e = std::make_unique<Person>( ) ; else e = std::make_unique<Entity>( ) ;
         e->load( source ) ;
         loaded.push_back( std::move( e ) ) ;
      }
   }
   std::cout << "Unserialized...\n" ;

   for ( auto &e : loaded ) e->print( ) ;
   loaded.clear( ) ;
   remove_work( ) ;
   return 0 ;
}
