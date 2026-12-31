// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the lines of main_py.py; the "relative error" is the absolute one: y minus the exact solution.
import 'dart:math' as Math;

num RungeKutta4(Function f, num t, num y, num dt){
  num k1 = dt * f(t,y);
  num k2 = dt * f(t+0.5*dt, y + 0.5*k1);
  num k3 = dt * f(t+0.5*dt, y + 0.5*k2);
  num k4 = dt * f(t + dt, y + k3);
  return y + (1/6) * (k1 + 2*k2 + 2*k3 + k4);
}

// "%+.4e": toStringAsExponential writes no plus sign and e-7 instead of e-07
String exponential(num x) {
  final parts = x.toStringAsExponential(4).split('e');
  return '${x < 0 ? '' : '+'}${parts[0]}e${parts[1][0]}${parts[1].substring(1).padLeft(2, '0')}';
}

void main(){
  num t  = 0;
  num dt = 0.1;
  num tf = 10;
  num totalPoints = ((tf-t)/dt).floor()+1;
  num y  = 1;
  Function f  = (num t, num y) => t * Math.sqrt(y);
  Function actual = (num t) => (1/16) * (t*t+4)*(t*t+4);
  for (num i = 0; i <= totalPoints; i++){
    num relativeError = y - actual(t);
    if (i%10 == 0){
      print('y(${t.toStringAsFixed(1).padLeft(4)}) =${y.toStringAsFixed(5).padLeft(10)} (relative error:${exponential(relativeError).padLeft(12)})');
    }
    y  = RungeKutta4(f, t, y, dt);
    t += dt;
  }
}
