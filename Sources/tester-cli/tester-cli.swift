import ArgumentParser
import zstd
import Foundation

enum Strategy: String, ExpressibleByArgument, CaseIterable {
    case d2d
    case s2s
}

@main
struct tester_cli: ParsableCommand {

    @Argument(help: "Path to input file to compress or decompress.")
    var inFile: String

    @Argument(help: "Path to output file.")
    var outFile: String

    @Option(name: .shortAndLong, help: "Compression/decompression strategy/API to use: d2d - Data-to-Data; s2s - Stream-to-Stream")
    var strategy: Strategy

    @Flag(name: .short, help: "Decompress the file instead of compressing.")
    var d = false

    mutating func run() throws {
    
        if !FileManager.default.fileExists(atPath: inFile) { 
            print("File", inFile, "does not exist.")
            return
        }

        switch strategy {
            case .d2d:
                if d {
                    decompressData2Data(inPath: inFile, outPath: outFile)
                } else {
                    compressData2Data(inPath: inFile, outPath: outFile)
                }
            case .s2s:
                if d {
                    decompressStream2Stream(inPath: inFile, outPath: outFile)
                } else {
                    compressStream2Stream(inPath: inFile, outPath: outFile)
                }
        }

    }
}