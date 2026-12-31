// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <vector>

template<class T>
class matrix
{
public:
    matrix( unsigned int nSize ) : 
      m_oData(nSize * nSize, 0), m_nSize(nSize) {}

      inline T& operator()(unsigned int x, unsigned int y)
      {
          return m_oData[x+m_nSize*y];
      }

      void identity()
      {
          int nCount = 0;
          int nStride = m_nSize + 1;
          std::generate( m_oData.begin(), m_oData.end(), 
              [&]() { return !(nCount++%nStride); } );
      }

      inline unsigned int size() { return m_nSize; }

private:
    std::vector<T>    m_oData;
    unsigned int      m_nSize;
};

int main()
{
    int nSize = 5;

    matrix<int> oMatrix( nSize );

    oMatrix.identity();

    std::cout << "\nIdentity_Matrix_n5: \n\n";
    for ( unsigned int y = 0; y < oMatrix.size(); y++ )
    {
        std::cout << "[";
        for ( unsigned int x = 0; x < oMatrix.size(); x++ )
        {
            if ( x > 0 ) std::cout << ", ";
            std::cout << oMatrix(x,y);
        }
        std::cout << "]" << std::endl;
    }
    return 0;
}
