// Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <utility>
#include <vector>

class cocktailSort
{
public:
    void sort( int* arr, int len )
    {
	bool notSorted = true;
	while( notSorted )
	{
	    notSorted = false;
	    for( int a = 0; a < len - 1; a++ )
	    {
		if( arr[a] > arr[a + 1] )
		{
		    sSwap( arr[a], arr[a + 1] );
		    notSorted = true;
		}
	    }

	    if( !notSorted ) break;
	    notSorted = false;

	    for( int a = len - 1; a > 0; a-- )
	    {
		if( arr[a - 1] > arr[a] )
		{
		    sSwap( arr[a], arr[a - 1] );
		    notSorted = true;
		}
	    }
	}
    }

private:
    void sSwap( int& a, int& b )
    {
	int t = a;
   	a = b; b = t;
    }
};

void sort_array(std::vector<int>& a) {
    cocktailSort cs;
    cs.sort(a.data(), (int)a.size());
}

static void show(const std::vector<int>& a) {
    for (size_t i = 0; i < a.size(); i++)
        std::cout << a[i] << (i + 1 == a.size() ? "\n" : " ");
}

int main() {
    std::vector<int> a = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
    show(a);
    sort_array(a);
    show(a);
}
