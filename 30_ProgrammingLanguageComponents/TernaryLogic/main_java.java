// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main{
	public static enum Trit{
		TRUE, MAYBE, FALSE;
		
		public Trit and(Trit other){
			if(this == TRUE){
				return other;
			}else if(this == MAYBE){
				return (other == FALSE) ? FALSE : MAYBE;
			}else{
				return FALSE;
			}
		}
		
		public Trit or(Trit other){
			if(this == TRUE){
				return TRUE;
			}else if(this == MAYBE){
				return (other == TRUE) ? TRUE : MAYBE;
			}else{
				return other;
			}
		}
		
		public Trit tIf(Trit other){
			if(this == TRUE){
				return other;
			}else if(this == MAYBE){
				return (other == TRUE) ? TRUE : MAYBE;
			}else{
				return TRUE;
			}
		}
		
		public Trit not(){
			if(this == TRUE){
				return FALSE;
			}else if(this == MAYBE){
				return MAYBE;
			}else{
				return TRUE;
			}
		}
		
		public Trit equals(Trit other){
			if(this == TRUE){
				return other;
			}else if(this == MAYBE){
				return MAYBE;
			}else{
				return other.not();
			}
		}

		// exclusive-or: the negation of equivalence
		public Trit xor(Trit other){
			return this.equals(other).not();
		}

		// the operand form pads TRUE to five columns, as the other languages print it
		public String pad(){
			return this == TRUE ? "TRUE " : name();
		}
	}
	public static void main(String[] args){
		Trit[] values = {Trit.FALSE, Trit.TRUE, Trit.MAYBE};
		System.out.println();
		System.out.println("Trit logical inverse, '~'");
		for(Trit a:values){
			System.out.println("  ~" + a.pad() + " = " + a.not());
		}
		System.out.println();
		System.out.println("Trit logical and, '&'");
		for(Trit a:values){
			for(Trit b:values){
				System.out.println("  " + a.pad() + " & " + b.pad() + " = " + a.and(b));
			}
		}
		System.out.println();
		System.out.println("Trit logical or, '|'");
		for(Trit a:values){
			for(Trit b:values){
				System.out.println("  " + a.pad() + " | " + b.pad() + " = " + a.or(b));
			}
		}
		System.out.println();
		System.out.println("Trit logical exclusive-or, '^'");
		for(Trit a:values){
			for(Trit b:values){
				System.out.println("  " + a.pad() + " ^ " + b.pad() + " = " + a.xor(b));
			}
		}
	}
}
