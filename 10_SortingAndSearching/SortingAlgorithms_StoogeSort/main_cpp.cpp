// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>

using namespace std;

class stooge
{
public:
    void sort( int* arr, int start, int end )
    {
        if( arr[start] > arr[end - 1] ) swap( arr[start], arr[end - 1] );
  int n = end - start; if( n > 2 )
  {
      n /= 3; sort( arr, start, end - n );
      sort( arr, start + n, end ); sort( arr, start, end - n );
        }
    }
};

static void show( const int* a, int m )
{
    for( int x = 0; x < m; x++ ) cout << ( x ? " " : "" ) << a[x];
    cout << "\n";
}

int main( int argc, char* argv[] )
{
    stooge s; int a[] = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1}, m = 10;
    show( a, m );
    s.sort( a, 0, m );
    show( a, m );
    return 0;
}
