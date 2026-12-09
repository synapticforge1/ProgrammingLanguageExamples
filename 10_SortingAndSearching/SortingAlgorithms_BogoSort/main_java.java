// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main
{
	public static void main(String[] args)
	{
		//Enter array to be sorted here
		int[] arr={4,2,5,1,3,2};

		Main now=new Main();
		now.display1D(arr);

		now.bogo(arr);

		now.display1D(arr);
	}
	void bogo(int[] arr)
	{
		while(!isSorted(arr))
			shuffle(arr);
	}
	void shuffle(int[] arr)
	{
		//Standard Fisher-Yates shuffle algorithm
		int i=arr.length-1;
		while(i>0)
			swap(arr,i--,(int)(Math.random()*i));
	}
	void swap(int[] arr,int i,int j)
	{
		int temp=arr[i];
		arr[i]=arr[j];
		arr[j]=temp;
	}
	boolean isSorted(int[] arr)
	{

		for(int i=1;i<arr.length;i++)
			if(arr[i]<arr[i-1])
				return false;
		return true;
	}
	void display1D(int[] arr)
	{
		for(int i=0;i<arr.length;i++)
			System.out.print(arr[i]+(i==arr.length-1?"":" "));
		System.out.println();
	}

}
