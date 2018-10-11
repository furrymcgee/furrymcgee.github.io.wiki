
#include "Interpolation.h"
#include <boost/numeric/ublas/lu.hpp>

using namespace boost::numeric::ublas;

namespace {

/**
 * Calculate the inverse matrix
 * @param inverse [in, out]
 **/
int inverse ( matrix<double>& inverse )
{
    typedef double T;

    typedef permutation_matrix<std::size_t> pmatrix;
    matrix<T> A ( inverse );

    // create a permutation matrix for the LU-factorization
    pmatrix pm ( A.size1() );

    // perform LU-factorization
    int res = lu_factorize ( A, pm );
    assert ( res == 0 );

    // create identity matrix of "inverse"
    inverse.assign ( identity_matrix<T> ( A.size1() ) );

    // backsubstitute to get the inverse
    lu_substitute ( A, pm, inverse );

    //cout << inverse << endl;
    return 0;
}

void hermite_matrix ( matrix<double>& M )
{
    M=zero_matrix<double> ( 4, 4 );
    M ( 0,0 ) =1;
    M ( 1,0 ) =1;
    M ( 1,1 ) =1;
    M ( 1,2 ) =1;
    M ( 1,3 ) =1;
    M ( 2,1 ) =1;
    M ( 3,1 ) =1;
    M ( 3,2 ) =2;
    M ( 3,3 ) =3;
}

void toeplitz_matrix ( matrix<double>& M )
{
    for ( signed i = 0; i < M.size1(); ++ i )
        for ( signed j = std::max ( i - 1, 0 ); j < std::min ( i + 2, signed ( M.size2 () ) ); ++ j )
            M ( i, j ) = ( i==j ) ? ( ( i==0 || i==M.size1()-1 ) ? 2 : 4 ) : 1;
}
}

