using System;
 
bool isNarcissist(int x)
{
    int b=0;
    string xs = x.ToString();
    int l = xs.Length;
    foreach (char c in xs)
    {
        b += Convert.ToInt32(Math.Pow(Convert.ToDouble(c-48), l));
    }
    if (x==b) {
        return true;
    } else {
        return false;
    }
}
 
int n = 28;
int cnt = 1;
int i = 0;
Console.WriteLine("Finding the first {0}, Narcissistic numbers:",n);
while (cnt < n+1)
{
    if (isNarcissist(i) == true)
    {
        Console.WriteLine("{0}, {1}", cnt, i);
        cnt++;
    }
    i++;
}
