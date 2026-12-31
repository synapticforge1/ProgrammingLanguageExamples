// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output format (the matrices and the "[%8.2f, ...]" rows of main_py.py; the Matrix class, folded into this file, now holds double). See ATTRIBUTION.md.
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>

class MatrixException {
private:
    std::string message_;
public:
    MatrixException(std::string message) : message_(message) {}
    std::string message() { return message_; }
};

/**
 * Generic class for matrices.
 */
template <class T>
class Matrix {
private:
    std::vector<T> v; // the data of matrix
    unsigned int m;   // the number of rows
    unsigned int n;   // the number of columns
protected:

    virtual void clear() {
        v.clear();
        m = n = 0;
    }
public:

    Matrix() {
        clear();
    }
    Matrix(unsigned int, unsigned int, T* = 0, unsigned int = 0);

    virtual ~Matrix() {
        clear();
    }
    Matrix& operator=(const Matrix&);
    std::vector<T> operator[](unsigned int) const;
    Matrix operator*(const Matrix&);

    inline unsigned int rowNum() const {
        return m;
    }

    inline unsigned int colNum() const {
        return n;
    }

    inline unsigned int size() const {
        return v.size();
    }

    inline void add(const T& t) {
        v.push_back(t);
    }
};

template <class T>
Matrix<T>::Matrix(unsigned int row, unsigned int col, T* data, unsigned int dataLength) {
    clear();
    if (row > 0 && col > 0) {
        m = row;
        n = col;
        unsigned int mxn = m * n;
        if (dataLength && data) {
            for (unsigned int i = 0; i < dataLength && i < mxn; i++) {
                v.push_back(data[i]);
            }
        }
    }
}

template<class T>
Matrix<T>& Matrix<T>::operator=(const Matrix<T>& other) {
    clear();
    if (other.m > 0 && other.n > 0) {
        m = other.m;
        n = other.n;
        unsigned int mxn = m * n;
        for (unsigned int i = 0; i < mxn && i < other.size(); i++) {
            v.push_back(other.v[i]);
        }
    }
    return *this;
}

template<class T>
std::vector<T> Matrix<T>::operator[](unsigned int index) const {
    std::vector<T> result;
    if (index >= m) {
        throw MatrixException("The row index is out of range.");
    } else if ((index + 1) * n > size()) {
        throw MatrixException("Too few data in matrix.");
    } else {
        unsigned int begin = index * n;
        unsigned int end = begin + n;
        for (unsigned int i = begin; i < end; i++) {
            result.push_back(v[i]);
        }
    }
    return result;
}

template<class T>
Matrix<T> Matrix<T>::operator*(const Matrix<T>& other) {
    Matrix result(m, other.n);
    if (n != other.m) {
        throw MatrixException("The row number of second matrix must be equal with the column number of first matrix!");
    } else if (m <= 0 || n <= 0 || other.n <= 0) {
        throw MatrixException("The number of rows and columns must be greater than zero!");
    } else if (m * n > size() || other.m * other.n > other.size()) {
        throw MatrixException("Too few data in matrix.");
    } else {
        for (unsigned int i = 0; i < m; i++) {
            for (unsigned int j = 0; j < other.n; j++) {
                T temp = v[i * n] * other.v[j];
                for (unsigned int k = 1; k < n; k++) {
                    temp += v[i * n + k] * other.v[k * other.n + j];
                }
                result.v.push_back(temp);
            }
        }
    }
    return result;
}

#define ARRAY_SIZE(x) (sizeof((x)) / sizeof((x)[0]))

int main() {
    double am[4][3] = {
        {-1,  1,  4},
        { 6, -4,  2},
        {-3,  5,  0},
        { 3,  7, -2},
    };
    double bm[3][4] = {
        {-1,  1,  4,  8},
        { 6,  9, 10,  2},
        {11, -4,  5, -3}
    };

    Matrix<double> a(ARRAY_SIZE(am), ARRAY_SIZE(am[0]), am[0], ARRAY_SIZE(am)*ARRAY_SIZE(am[0]));
    Matrix<double> b(ARRAY_SIZE(bm), ARRAY_SIZE(bm[0]), bm[0], ARRAY_SIZE(bm)*ARRAY_SIZE(bm[0]));
    Matrix<double> c;

    try {
        c = a * b;
        for (unsigned int i = 0; i < c.rowNum(); i++) {
            std::printf("[");
            for (unsigned int j = 0; j < c.colNum(); j++) {
                std::printf(j ? ", %8.2f" : "%8.2f", c[i][j]);
            }
            std::printf("]\n");
        }
    } catch (MatrixException& e) {
        std::cerr << e.message() << std::endl;
        return 1;
    }

} /* main() */
