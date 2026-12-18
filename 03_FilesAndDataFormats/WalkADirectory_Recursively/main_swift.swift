// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to walk the fixture tree rsc/music and print the matches as sorted relative paths. See ATTRIBUTION.md.
import Foundation

let fileSystem = FileManager.default
let rootPath = "rsc/music"
var found: [String] = []

// Enumerate the directory tree (which likely recurses internally)...

if let fsTree = fileSystem.enumerator(atPath: rootPath) {

    while let fsNodeName = fsTree.nextObject() as? String {

        let fullPath = "\(rootPath)/\(fsNodeName)"

        var isDir: ObjCBool = false
        fileSystem.fileExists(atPath: fullPath, isDirectory: &isDir)

        if !isDir.boolValue && (fsNodeName as NSString).pathExtension == "mp3" {
            found.append(fsNodeName)
        }
    }
}

found.sort()
for name in found {
    print(name)
}
