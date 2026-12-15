# Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated to call ReportEvent with ccall: EventCreate needs administrator rights for a new source (D39). See ATTRIBUTION.md.
const SOURCE = "WriteToWindowsEventLog"
const MESSAGE = "Rosetta Code example: write to the Windows event log"

h = ccall((:RegisterEventSourceW, "advapi32"), stdcall, Ptr{Cvoid}, (Ptr{Cvoid}, Cwstring), C_NULL, SOURCE)
if h == C_NULL
    println(stderr, "RegisterEventSource failed: ", Libc.GetLastError())
    exit(1)
end
msg = Base.cconvert(Cwstring, MESSAGE)
# EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
ok = GC.@preserve msg begin
    strings = Ptr{UInt16}[Base.unsafe_convert(Cwstring, msg)]
    ccall((:ReportEventW, "advapi32"), stdcall, Int32,
          (Ptr{Cvoid}, UInt16, UInt16, UInt32, Ptr{Cvoid}, UInt16, UInt32, Ptr{Ptr{UInt16}}, Ptr{Cvoid}),
          h, 4, 0, 1000, C_NULL, 1, 0, strings, C_NULL)
end
err = Libc.GetLastError()
ccall((:DeregisterEventSource, "advapi32"), stdcall, Int32, (Ptr{Cvoid},), h)
if ok == 0
    println(stderr, "ReportEvent failed: ", err)
    exit(1)
end
println("Wrote event 1000 (Information) from source ", SOURCE, " to the Windows Application log")
