import Foundation


  func createFile(ofSize fileSize: Int, named : String) {
    let fileURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(named)
    
    let arrayChunk = ["1234567890", "0987654321", "1112223334", "4443332221", "0000000000", "9999999999"]

    var s = arrayChunk[0]

    let iterCount = fileSize / arrayChunk[0].count

    for _ in 1..<iterCount {
      let idx = Int.random(in: 0...5)
      s.append(arrayChunk[idx])
    }

    let sData = s.data(using: .utf8)!
    try? sData.write(to: fileURL)

  }

  public func compressData2Data(inPath : String, outPath : String) {
    let sourceURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(inPath)
    let dstURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(outPath)

    let dataIn = try? Data(contentsOf : sourceURL)
    let dataOut = try? ZStd.compress(dataIn!)

    try? dataOut!.write(to: dstURL)  
  }

  public func compressStream2Stream(inPath : String, outPath : String) {
    let sourceURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(inPath)
    let dstURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(outPath)

    let inStream = InputStream(url: sourceURL)
    let outStream: OutputStream? = OutputStream(url: dstURL, append: false)

    try? ZStd.compress(src: inStream!, dst: outStream!) 
  }

  public func decompressData2Data(inPath: String, outPath: String) {
    let sourceURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(inPath)
    let dstURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(outPath)

    let dataIn = try? Data(contentsOf : sourceURL)
    let dataOut = try? ZStd.decompress(dataIn!)

    if let dataOut {
      try? dataOut.write(to:dstURL)
    }
  }

  public func decompressStream2Stream(inPath: String, outPath: String) {
    let sourceURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(inPath)
    let dstURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(outPath)

    let inStream = InputStream(url: sourceURL)
    let outStream: OutputStream? = OutputStream(url: dstURL, append: false)
    
    try? ZStd.decompress(src: inStream!, dst: outStream!) 
  }

  func compareFiles(path1: String, path2: String) -> Bool {
  
    return FileManager.default.contentsEqual(atPath: path1, andPath: path2)
  }

  func concatFiles(path1: String, path2: String, toPath: String) {
    let url1 = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(path1)
    let url2 = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(path2)
    let url = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(toPath)
    var d1 = try? Data(contentsOf: url1)
    let d2 = try? Data(contentsOf: url2)   

    d1!.append(d2!)
    try? d1!.write(to: url)
  }

  func getFileSize(atPath path: String) -> Int64 {
    var rv: Int64 = 0
    if let attrs = try? FileManager.default.attributesOfItem(atPath: path),
        let size = attrs[.size] as? Int64 {
      rv = size
    }
    return rv
  }
