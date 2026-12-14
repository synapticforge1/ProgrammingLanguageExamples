// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
// No normalization and no percent-decoding.
let urls = [
    "foo://example.com:8042/over/there?name=ferret#nose"
    "urn:example:animal:ferret:nose"
    "jdbc:mysql://test_user:ouupppssss@localhost:3306/sakila?profileSQL=true"
    "ftp://ftp.is.co.za/rfc/rfc1808.txt"
    "http://www.ietf.org/rfc/rfc2396.txt#header1"
    "ldap://[2001:db8::7]/c=GB?objectClass=one&objectClass=two"
    "mailto:John.Doe@example.com"
    "news:comp.infosystems.www.servers.unix"
    "tel:+1-816-555-1212"
    "telnet://192.0.2.16:80/"
    "urn:oasis:names:specification:docbook:dtd:xml:4.1.2"
    "ssh://alice@example.com"
    "https://bob:pass@example.com/place"
    "http://example.com/?a=1&b=2+2&c=3&c=4&d=%65%6e%63%6F%64%65%64"
]

let parse (url: string) =
    let mutable rest = url
    let mutable scheme : string option = None
    let mutable authority : string option = None
    let mutable query = ""
    let mutable fragment = ""

    let i = rest.IndexOf '#'
    if i >= 0 then
        fragment <- rest.Substring(i + 1)
        rest <- rest.Substring(0, i)
    let i = rest.IndexOf '?'
    if i >= 0 then
        query <- rest.Substring(i + 1)
        rest <- rest.Substring(0, i)
    let i = rest.IndexOf ':'
    if i > 0 && not (rest.Substring(0, i).Contains "/") then
        scheme <- Some (rest.Substring(0, i))
        rest <- rest.Substring(i + 1)
    if rest.StartsWith "//" then
        rest <- rest.Substring 2
        let j = match rest.IndexOf '/' with -1 -> rest.Length | k -> k
        authority <- Some (rest.Substring(0, j))
        rest <- rest.Substring j

    printfn "Parsing %s" url
    scheme |> Option.iter (fun s -> printfn "scheme: %s" s)
    match authority with
    | Some auth ->
        let mutable hostport = auth
        let at = auth.LastIndexOf '@'
        if at >= 0 then
            let userinfo = auth.Substring(0, at)
            hostport <- auth.Substring(at + 1)
            let c = userinfo.IndexOf ':'
            if c >= 0 then
                printfn "username: %s" (userinfo.Substring(0, c))
                printfn "password: %s" (userinfo.Substring(c + 1))
            else
                printfn "username: %s" userinfo
        let mutable host = hostport
        let mutable port = ""
        let rb = hostport.IndexOf ']'
        let colon = hostport.LastIndexOf ':'
        if colon > rb then
            host <- hostport.Substring(0, colon)
            port <- hostport.Substring(colon + 1)
        if host.Length > 0 then printfn "host: %s" host
        if port.Length > 0 then printfn "port: %s" port
    | None -> ()
    if rest.Length > 0 then printfn "path: %s" rest
    if query.Length > 0 then printfn "query: %s" query
    if fragment.Length > 0 then printfn "fragment: %s" fragment
    printfn ""

for url in urls do parse url
