// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let url = "https://www.timeanddate.com/worldclock/timezone/utc"
let saved = "rsc/utc_page.html"

func fetchLive() -> String? {
    var request = URLRequest(url: URL(string: url)!, timeoutInterval: 15)
    request.setValue("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36", forHTTPHeaderField: "User-Agent")
    let sem = DispatchSemaphore(value: 0)
    nonisolated(unsafe) var result: String? = nil
    URLSession.shared.dataTask(with: request) { data, response, _ in
        if let http = response as? HTTPURLResponse, http.statusCode == 200, let data = data {
            result = String(data: data, encoding: .utf8)
        }
        sem.signal()
    }.resume()
    sem.wait()
    return result
}

func firstGroup(_ page: String, _ pattern: String) -> String? {
    guard let re = try? NSRegularExpression(pattern: pattern),
          let m = re.firstMatch(in: page, range: NSRange(page.startIndex..., in: page)),
          let r = Range(m.range(at: 1), in: page) else { return nil }
    return String(page[r])
}

let offline = ProcessInfo.processInfo.environment["RC_OFFLINE"] == "1" || CommandLine.arguments.dropFirst().contains("--offline")
var page: String? = nil
if !offline {
    page = fetchLive()
    if page == nil { FileHandle.standardError.write("live fetch failed, using saved page \(saved)\n".data(using: .utf8)!) }
}
if page == nil { page = try? String(contentsOfFile: saved, encoding: .utf8) }

guard let text = page,
      let t = firstGroup(text, #"id=ct\s[^>]*>([^<]*)<"#),
      let d = firstGroup(text, #"id=ctdat>([^<]*)<"#) else {
    FileHandle.standardError.write("time not found in page\n".data(using: .utf8)!)
    exit(1)
}
print("\(d) \(t) UTC")
