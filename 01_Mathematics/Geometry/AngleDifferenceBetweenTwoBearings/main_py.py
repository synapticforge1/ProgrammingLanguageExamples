# Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D5): delta_bearing returned (b2-b1)%180, which does not give the task's -180 to +180 result (-95, 90 gave 5 instead of -175). It now uses the Rosetta Code C/Rust method: fmod by 360, then fold into -180 <= r < 180 (every step is exact, so every language prints the same digits).
import math

def  delta_bearing(b1 , b2):
	r = math.fmod(b2-b1, 360.0)
	if r < -180.0: r += 360.0
	elif r >= 180.0: r -= 360.0
	return r

if __name__=="__main__":
	dataSet = [
		[20, 45],
		[-45, 45],
		[-85, 90],
		[-95, 90],
		[-45, 125],
		[-45, 145],
		[29.4803, -88.6381], 
    	[-78.3251, -159.036],
		[-70099.74233810938, 29840.67437876723],
		[-165313.6666297357, 33693.9894517456],
		[1174.8380510598456, -154146.66490124757],
		[60175.77306795546, 42213.07192354373]]
	#
	print(f".{' b1 ':-^20}.{' b2 ':-^20}.{' db ':-^20}.")
	for d in dataSet:print(f"| {d[0]: > 19.11f}| {d[1]: > 19.11f}| {delta_bearing(d[0],d[1]): > 19.11f}|")
