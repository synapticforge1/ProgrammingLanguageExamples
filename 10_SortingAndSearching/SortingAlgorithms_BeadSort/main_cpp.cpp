// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
//this algorithm only works with positive, whole numbers.
//O(2n) time complexity where n is the summation of the whole list to be sorted.
//O(3n) space complexity.

#include <iostream>
#include <vector>

using std::cout;
using std::vector;

void distribute(int dist, vector<int> &List) {
	//*beads* go down into different buckets using gravity (addition).
    if (dist > (int)List.size() )
        List.resize(dist); //resize if too big for current vector

    for (int i=0; i < dist; i++)
        List[i]++;
}

vector<int> beadSort(int *myints, int n) {
    vector<int> list, list2, fifth (myints, myints + n);

    for (int i=0; i < (int)fifth.size(); i++)
        distribute (fifth[i], list);

    //second part

    for (int i=0; i < (int)list.size(); i++)
        distribute (list[i], list2);

    return list2;
}

int main() {
    int myints[] = {5, 3, 1, 7, 4, 1, 1, 20};
    int n = sizeof(myints)/sizeof(int);
    for (int i = 0; i < n; i++)
        cout << myints[i] << (i == n - 1 ? "\n" : " ");
    vector<int> sorted = beadSort(myints, n);
    // the beads come out in descending order; print them ascending
    for (int i = (int)sorted.size() - 1; i >= 0; i--)
        cout << sorted[i] << (i == 0 ? "\n" : " ");
}
