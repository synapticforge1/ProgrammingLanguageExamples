// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (the 3x3 matrix and the output format of main_py.py). See ATTRIBUTION.md.
#include <iostream>

int main(){
    const int l = 3;
    const int w = 3;
    int m1[l][w] = {{1,2,3}, {4,5,6}, {7,8,9}};
    int m2[w][l];

    for(int i=0; i<w; i++){
        for(int x=0; x<l; x++){
            m2[i][x]=m1[x][i];
        }
    }

    // This is just output...

    std::cout << "Original:\n";
    for(int i=0; i<l; i++){
        std::cout << "  [";
        for(int x=0; x<w; x++){
            std::cout << m1[i][x] << (x == w - 1 ? "]\n" : ", ");
        }
    }

    std::cout << "\nTransposed:\n";
    for(int i=0; i<w; i++){
        std::cout << "  [";
        for(int x=0; x<l; x++){
            std::cout << m2[i][x] << (x == l - 1 ? "]\n" : ", ");
        }
    }

    std::cout << std::endl;

    return 0;
}
