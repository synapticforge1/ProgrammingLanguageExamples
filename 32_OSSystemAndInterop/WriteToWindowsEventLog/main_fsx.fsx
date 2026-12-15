// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Runtime.InteropServices

module Native =
    [<DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)>]
    extern IntPtr RegisterEventSourceW(string serverName, string sourceName)

    [<DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)>]
    extern bool ReportEventW(IntPtr h, uint16 kind, uint16 category, uint32 eventId, IntPtr sid,
                             uint16 numStrings, uint32 dataSize, string[] strings, IntPtr rawData)

    [<DllImport("advapi32.dll", SetLastError = true)>]
    extern bool DeregisterEventSource(IntPtr h)

let source = "WriteToWindowsEventLog"
let message = "Rosetta Code example: write to the Windows event log"

let h = Native.RegisterEventSourceW(null, source)
if h = IntPtr.Zero then
    eprintfn "RegisterEventSource failed: %d" (Marshal.GetLastWin32Error())
    exit 1
// EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
let ok = Native.ReportEventW(h, 4us, 0us, 1000u, IntPtr.Zero, 1us, 0u, [| message |], IntPtr.Zero)
let err = Marshal.GetLastWin32Error()
Native.DeregisterEventSource(h) |> ignore
if not ok then
    eprintfn "ReportEvent failed: %d" err
    exit 1
Console.OutputEncoding <- Text.UTF8Encoding(false)
printfn "Wrote event 1000 (Information) from source %s to the Windows Application log" source
