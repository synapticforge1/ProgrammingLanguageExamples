# Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: the task's twelfth angle 399 is added (it was missing), the angles are floats so every number prints with a decimal point ("-2.0", not "-2"), and the table row is built from three f-strings instead of backslash continuations, which put 18 stray spaces inside the row.
import math

def normalize(angle, n): 
    while angle <= -n: 
        angle += n
    while angle >= n: 
        angle -= n
    return angle

def normalize_deg(angle): return normalize(angle, 360)
def normalize_grad(angle): return normalize(angle, 400)
def normalize_mil(angle): return normalize(angle, 6400)
def normalize_rad(angle): return normalize(angle, 2 * math.pi)
def deg_to_grad(angle): return angle * 10 / 9
def deg_to_mil(angle): return angle * 160 / 9
def deg_to_rad(angle): return angle * math.pi / 180
def grad_to_deg(angle): return angle * 9 / 10
def grad_to_mil(angle): return angle * 16
def grad_to_rad(angle): return angle * math.pi / 200
def mil_to_deg(angle): return angle * 9 / 160
def mil_to_grad(angle): return angle / 16
def mil_to_rad(angle): return angle * math.pi / 3200
def rad_to_deg(angle): return angle * 180 / math.pi
def rad_to_grad(angle): return angle * 200 / math.pi
def rad_to_mil(angle): return angle * 3200 / math.pi
def identity(angle): return angle

def print_angles(*angles):
    rnd = lambda a: round(a, 4)
    names = ["Degrees", "Gradians", "Mils", "Radians"]
    normal = [normalize_deg, normalize_grad, normalize_mil, normalize_rad]
    convert = [
        [lambda a: a, deg_to_grad, deg_to_mil, deg_to_rad],
        [grad_to_deg, lambda a: a, grad_to_mil, grad_to_rad],
        [mil_to_deg, mil_to_grad, lambda a: a, mil_to_rad],
        [rad_to_deg, rad_to_grad, rad_to_mil, lambda a: a]    ]
    print(f"{'Angle':<16}{'Normalized':<16}{'Unit':<16}{'Degrees':<16}{'Gradians':<16}{'Mils':<16}{'Radians':<16}")
    for angle in angles:
        for i in range(4):
            n_angle = normal[i](angle)
            print(f"{rnd(angle):<16}{rnd(n_angle):<16}{names[i]:<16}{rnd(convert[i][0](n_angle)):<16}"
                  f"{rnd(convert[i][1](n_angle)):<16}{rnd(convert[i][2](n_angle)):<16}"
                  f"{rnd(convert[i][3](n_angle)):<16}")

if __name__ == "__main__": 
    print_angles(-2.0, -1.0, 0.0, 1.0, 2.0, 6.2831853, 16.0, 57.2957795, 359.0, 399.0, 6399.0, 1_000_000.0)