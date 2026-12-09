#! dotnet script
void runner() {
    foreach (var i in Enumerable.Range(1,100000).ToArray()) {
        Console.Write(string.Format("{0} ",i));}
    Console.WriteLine("");}
DateTime start = DateTime.Now;
runner();
Console.WriteLine((DateTime.Now - start).TotalMilliseconds + " ms");
