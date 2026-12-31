// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.IO;
using System.Net.Http;
using System.Text.RegularExpressions;

const string Url = "https://www.timeanddate.com/worldclock/timezone/utc";
const string Saved = "rsc/utc_page.html";

bool offline = Environment.GetEnvironmentVariable("RC_OFFLINE") == "1" || Array.IndexOf(args, "--offline") >= 0;
string? page = null;
if (!offline)
{
    try
    {
        using var client = new HttpClient { Timeout = TimeSpan.FromSeconds(15) };
        client.DefaultRequestHeaders.UserAgent.ParseAdd("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36");
        page = await client.GetStringAsync(Url);
    }
    catch (Exception e)
    {
        Console.Error.WriteLine($"live fetch failed, using saved page {Saved}: {e.Message}");
    }
}
page ??= File.ReadAllText(Saved);

var t = Regex.Match(page, @"id=ct\s[^>]*>([^<]*)<");
var d = Regex.Match(page, @"id=ctdat>([^<]*)<");
if (!t.Success || !d.Success)
{
    Console.Error.WriteLine("time not found in page");
    return 1;
}
Console.WriteLine($"{d.Groups[1].Value} {t.Groups[1].Value} UTC");
return 0;
