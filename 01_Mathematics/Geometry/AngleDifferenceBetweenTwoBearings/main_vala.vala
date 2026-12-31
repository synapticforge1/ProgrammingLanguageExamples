// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.; fmod is loaded from libm.so.6 by dlopen because valac does not link libm by itself.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);

[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn2 (double x, double y);

double delta_bearing (LibmFn2 c_fmod, double b1, double b2) {
    double r = c_fmod (b2 - b1, 360.0);
    if (r < -180.0) return r + 360.0;
    if (r >= 180.0) return r - 360.0;
    return r;
}

void main () {
    void* m = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    LibmFn2 c_fmod = (LibmFn2) dlsym (m, "fmod");
    double[] data = {
        20, 45, -45, 45, -85, 90, -95, 90, -45, 125, -45, 145,
        29.4803, -88.6381, -78.3251, -159.036,
        -70099.74233810938, 29840.67437876723,
        -165313.6666297357, 33693.9894517456,
        1174.8380510598456, -154146.66490124757,
        60175.77306795546, 42213.07192354373
    };
    print (".-------- b1 --------.-------- b2 --------.-------- db --------.\n");
    for (int i = 0; i < 12; i++) {
        double b1 = data[2 * i];
        double b2 = data[2 * i + 1];
        print ("| %19.11f| %19.11f| %19.11f|\n", b1, b2, delta_bearing (c_fmod, b1, b2));
    }
}
