import math

def main():
    print_angles(-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 6399, 1_000_000)

def print_angles(*angles):
    names = ["Degrees", "Gradians", "Mils", "Radians"]
    rnd = lambda a: round(a, 4)
    normal = [normalize_deg, normalize_grad, normalize_mil, normalize_rad]
    convert = [
        [lambda a: a, deg_to_grad, deg_to_mil, deg_to_rad],
        [grad_to_deg, lambda a: a, grad_to_mil, grad_to_rad],
        [mil_to_deg, mil_to_grad, lambda a: a, mil_to_rad],
        [rad_to_deg, rad_to_grad, rad_to_mil, lambda a: a]
    ]
    print(f"{'Angle':<16}{'Normalized':<16}{'Unit':<16}{'Degrees':<16}{'Gradians':<16}{'Mils':<16}{'Radians':<16}")
    for angle in angles:
        for i in range(4):
            n_angle = normal[i](angle)
            print(f"{rnd(angle):<16}{rnd(n_angle):<16}{names[i]:<16}{rnd(convert[i][0](n_angle)):<16}{rnd(convert[i][1](n_angle)):<16}{rnd(convert[i][2](n_angle)):<16}{rnd(convert[i][3](n_angle)):<16}")

def normalize_deg(angle):
    return normalize(angle, 360)

def normalize_grad(angle):
    return normalize(angle, 400)

def normalize_mil(angle):
    return normalize(angle, 6400)

def normalize_rad(angle):
    return normalize(angle, 2 * math.pi)

def normalize(angle, n):
    while angle <= -n:
        angle += n
    while angle >= n:
        angle -= n
    return angle

def deg_to_grad(angle):
    return angle * 10 / 9

def deg_to_mil(angle):
    return angle * 160 / 9

def deg_to_rad(angle):
    return angle * math.pi / 180

def grad_to_deg(angle):
    return angle * 9 / 10

def grad_to_mil(angle):
    return angle * 16

def grad_to_rad(angle):
    return angle * math.pi / 200

def mil_to_deg(angle):
    return angle * 9 / 160

def mil_to_grad(angle):
    return angle / 16

def mil_to_rad(angle):
    return angle * math.pi / 3200

def rad_to_deg(angle):
    return angle * 180 / math.pi

def rad_to_grad(angle):
    return angle * 200 / math.pi

def rad_to_mil(angle):
    return angle * 3200 / math.pi

if __name__ == "__main__":
    main()


