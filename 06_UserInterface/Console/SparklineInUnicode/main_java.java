// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and binning. See ATTRIBUTION.md.
import java.io.PrintStream;
import java.util.Locale;

public class Main
{
	String bars="▁▂▃▄▅▆▇█";
	public static void main(String[] args) throws Exception
	{
		System.setOut(new PrintStream(System.out, true, "UTF-8"));
		Main now=new Main();
		String[] lines={"0 0 1 1", " 0 1 19 20", " 0 999 4000 4999 7000 7999",
			"1 2 3 4 5 6 7 8 7 6 5 4 3 2 1", "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 "};
		for(String s:lines)
		{
			String[] tok=s.trim().split("[\\s,]+");
			float[] arr=new float[tok.length];
			for(int i=0;i<tok.length;i++)
				arr[i]=Float.parseFloat(tok[i]);
			System.out.println();
			System.out.println("Numbers: "+s);
			now.display1D(arr);
			System.out.println("  "+now.getSparkline(arr));
		}
	}
	public void display1D(float[] arr)
	{
		float min=Integer.MAX_VALUE;
		float max=Integer.MIN_VALUE;
		for(int i=0;i<arr.length;i++)
		{
			if(arr[i]<min)
				min=arr[i];
			if(arr[i]>max)
				max=arr[i];
		}
		System.out.println(String.format(Locale.ROOT,"  min: %f; max: %f",min,max));
	}
	public String getSparkline(float[] arr)
	{
		float min=Integer.MAX_VALUE;
		float max=Integer.MIN_VALUE;
		for(int i=0;i<arr.length;i++)
		{
			if(arr[i]<min)
				min=arr[i];
			if(arr[i]>max)
				max=arr[i];
		}
		float range=max-min;
		int num=bars.length();
		String line="";
		for(int i=0;i<arr.length;i++)
		{
			line+=bars.charAt(Math.min(num-1,(int)((arr[i]-min)/range*num)));
		}
		return line;
	}
}
