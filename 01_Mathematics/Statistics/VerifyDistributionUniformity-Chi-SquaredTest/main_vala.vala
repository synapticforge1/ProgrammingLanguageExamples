// Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (has_target = false)]
delegate double Ifctn (double t);

/* Numerical integration method */
double simpson3_8 (Ifctn f, double a, double b, int n) {
    double h = (b - a) / n;
    double h1 = h / 3.0;
    double sum = f (a) + f (b);

    for (int j = 3 * n - 1; j > 0; j--) {
        double l1 = (j % 3 != 0) ? 3.0 : 2.0;
        sum += l1 * f (a + h1 * j);
    }
    return h * sum / 8.0;
}

const int A = 12;
double[]? coefs = null;

double gamma_spouge (double z) {
    double a = A;

    if (coefs == null) {
        double k1_factrl = 1.0;
        coefs = new double[A];
        coefs[0] = Math.sqrt (2.0 * Math.PI);
        for (int k = 1; k < A; k++) {
            coefs[k] = Math.exp (a - k) * Math.pow (a - k, k - 0.5) / k1_factrl;
            k1_factrl *= -k;
        }
    }

    double accum = coefs[0];
    for (int k = 1; k < A; k++) {
        accum += coefs[k] / (z + k);
    }
    accum *= Math.exp (-(z + a)) * Math.pow (z + a, z + 0.5);
    return accum / z;
}

double aa1;
double f0 (double t) {
    return Math.pow (t, aa1) * Math.exp (-t);
}

double gamma_incomplete_q (double a, double x) {
    double h = 1.5e-2;  /* approximate integration step size */

    /* this cuts off the tail of the integration to speed things up */
    aa1 = a - 1;
    double y = aa1;
    while (f0 (y) * (x - y) > 2.0e-8 && y < x) y += 0.4;
    if (y > x) y = x;

    return 1.0 - simpson3_8 (f0, 0, y, (int) (y / h)) / gamma_spouge (a);
}

double chi2_uniform_distance (double[] ds) {
    double expected = 0.0;
    double sum = 0.0;

    foreach (double d in ds) expected += d;
    expected /= ds.length;

    foreach (double d in ds) {
        double x = d - expected;
        sum += x * x;
    }
    return sum / expected;
}

double chi2_probability (int dof, double distance) {
    return gamma_incomplete_q (0.5 * dof, 0.5 * distance);
}

bool chi_is_uniform (double[] dset, double significance) {
    int dof = dset.length - 1;
    double dist = chi2_uniform_distance (dset);
    return chi2_probability (dof, dist) > significance;
}

void report (double[] ds) {
    print ("Data set: [");
    for (int l = 0; l < ds.length; l++)
        print ("%s%.0f", l > 0 ? ", " : "", ds[l]);
    print ("]\n");
    double dist = chi2_uniform_distance (ds);
    int dof = ds.length - 1;
    print ("dof: %d distance: %.4f\n", dof, dist);
    double prob = chi2_probability (dof, dist);
    print ("probability: %.4f\n", prob);
    print ("uniform?  %s\n", chi_is_uniform (ds, 0.05) ? "Yes" : "No");
}

void main () {
    report ({ 199809, 200665, 199607, 200270, 199649 });
    report ({ 522573, 244456, 139979, 71531, 21461 });
}
