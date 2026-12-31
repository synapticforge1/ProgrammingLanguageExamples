// Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output format (Main class first for the single-file launcher). See ATTRIBUTION.md.
public class Main {
    public static void main(String[] args){
        Approx x1 = new Approx(100, 1.1);
        Approx y1 = new Approx(50, 1.2);
        Approx x2 = new Approx(200, 2.2);
        Approx y2 = new Approx(100, 2.3);
        
        System.out.println("Distance between points");
        System.out.println("  p1: (" + x1 + ", " + y1 + ")");
        System.out.println("  and p2: (" + x2 + ", " + y2 + ")");
        // the methods change the receiver, so the points are printed first
        x1.sub(x2).pow(2).add(y1.sub(y2).pow(2)).pow(0.5);
        
        System.out.println("  = " + x1);
    }
}

class Approx {
    private double value;
    private double error;
    
    public Approx(){this.value = this.error = 0;}
    
    public Approx(Approx b){
        this.value = b.value;
        this.error = b.error;
    }
    
    public Approx(double value, double error){
        this.value = value;
        this.error = error;
    }
    
    public Approx add(Approx b){
        value+= b.value;
        error = Math.sqrt(error * error + b.error * b.error);
        return this;
    }
    
    public Approx add(double b){
        value+= b;
        return this;
    }
    
    public Approx sub(Approx b){
        value-= b.value;
        error = Math.sqrt(error * error + b.error * b.error);
        return this;
    }
    
    public Approx sub(double b){
        value-= b;
        return this;
    }
    
    public Approx mult(Approx b){
        double oldVal = value;
        value*= b.value;
        error = Math.sqrt(value * value * (error*error) / (oldVal*oldVal) +
                                  (b.error*b.error) / (b.value*b.value));
        return this;
    }

    public Approx mult(double b){
        value*= b;
        error = Math.abs(b * error);
        return this;
    }
    
    public Approx div(Approx b){
        double oldVal = value;
        value/= b.value;
        error = Math.sqrt(value * value * (error*error) / (oldVal*oldVal) +
                                  (b.error*b.error) / (b.value*b.value));
        return this;
    }

    public Approx div(double b){
        value/= b;
        error = Math.abs(b * error);
        return this;
    }
    
    public Approx pow(double b){
        double oldVal = value;
        value = Math.pow(value, b);
        error = Math.abs(value * b * (error / oldVal));
        return this;
    }
    
    // 14 significant digits, an exact tie going to the even digit; Double.toString is the shortest form, ".0" on a whole number (D74: the last digits of the full values depend on the math library)
    private static String fmt(double x) {
        return Double.toString(new java.math.BigDecimal(x).round(new java.math.MathContext(14, java.math.RoundingMode.HALF_EVEN)).doubleValue());
    }

    @Override
    public String toString(){return "I(value=" + fmt(value) + ", delta=" + fmt(error) + ")";}
}
