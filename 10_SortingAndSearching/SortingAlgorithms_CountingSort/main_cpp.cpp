// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <utility>
#include <vector>

#include <climits>
#include <cstring>

class cSort
{
public:
    void sort( int* arr, int len )
    {
        int mi, mx, z = 0; findMinMax( arr, len, mi, mx );
        int nlen = ( mx - mi ) + 1; int* temp = new int[nlen];
        memset( temp, 0, nlen * sizeof( int ) );

        for( int i = 0; i < len; i++ ) temp[arr[i] - mi]++;

        for( int i = mi; i <= mx; i++ )
        {
            while( temp[i - mi] )
            {
                arr[z++] = i;
                temp[i - mi]--;
            }
        }

        delete [] temp;
    }

private:
    void findMinMax( int* arr, int len, int& mi, int& mx )
    {
        mi = INT_MAX; mx = 0;
        for( int i = 0; i < len; i++ )
        {
            if( arr[i] > mx ) mx = arr[i];
            if( arr[i] < mi ) mi = arr[i];
        }
    }
};

void sort_array(std::vector<int>& a) {
    cSort s;
    s.sort(a.data(), (int)a.size());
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
