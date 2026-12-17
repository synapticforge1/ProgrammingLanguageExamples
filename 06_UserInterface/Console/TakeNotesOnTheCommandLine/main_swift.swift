// Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 on Linux (the original uses the Swift 1 API: Process.arguments, NSFileManager, println). See ATTRIBUTION.md.
import Foundation

let args = CommandLine.arguments
let manager = FileManager.default
let currentPath = manager.currentDirectoryPath

// Create file if it doesn't exist
if !manager.fileExists(atPath: currentPath + "/notes.txt") {
    print("notes.txt doesn't exist")
    manager.createFile(atPath: currentPath + "/notes.txt", contents: nil, attributes: nil)
}

// handler is what is used to write to the file
let handler = FileHandle(forUpdatingAtPath: currentPath + "/notes.txt")

// Print the file if there are no args
if args.count == 1 {
    let str = try! String(contentsOfFile: currentPath + "/notes.txt", encoding: .utf8)
    print(str)
    exit(0)
}

let time = Date()
let format = DateFormatter()
format.dateFormat = "yyyy.MM.dd 'at' HH:mm:ss zzz"
let timeData = (format.string(from: time) + "\n").data(using: .utf8, allowLossyConversion: false)

// We're writing to the end of the file
handler?.seekToEndOfFile()
handler?.write(timeData!)

var str = "\t"
for i in 1..<args.count {
    str += args[i] + " "
}

str += "\n"

let strData = str.data(using: .utf8, allowLossyConversion: false)
handler?.write(strData!)
