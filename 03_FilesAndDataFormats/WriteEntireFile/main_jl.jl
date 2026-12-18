# Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed (D82): works in a fresh work_jl/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
function writeFile(filename, data)
	f = open(filename, "w")
	write(f, data)
	close(f)
end

# Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
function removeWork()
	for _ in 1:50
		try
			rm("work_jl"; force=true, recursive=true)
		catch
		end
		isdir("work_jl") || return
		sleep(0.02)
	end
	error("cannot remove work_jl")
end

removeWork()
mkpath("work_jl")

writeFile("work_jl/filename.txt", "Old content, longer than the new text.")
println("wrote filename.txt (", filesize("work_jl/filename.txt"), " bytes)")

writeFile("work_jl/filename.txt", "Sample text.")
println("overwrote filename.txt (", filesize("work_jl/filename.txt"), " bytes)")

println("read back: ", read("work_jl/filename.txt", String))
removeWork()
