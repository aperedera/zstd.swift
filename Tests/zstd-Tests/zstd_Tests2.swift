import XCTest
//import helpers
@testable import zstd

final class zstd_Tests2: XCTestCase {

  static let SMALL_1 = "small-1.txt"
  //let SMALL_2 = "small-2.txt"
  static let SMALL_COMBO = "small-combo.txt"
  static let SMALL_1_COMP = "small-1.zst"
  //let SMALL_2_COMP = "small-2.zst"
  static let SMALL_COMBO_COMP = "small-combo.zst"

  static let LARGE_1 = "large-1.txt"
  //let large_2 = "large-2.txt"
  static let LARGE_COMBO = "large-combo.txt"
  static let LARGE_1_COMP = "large-1.zst"
  //let large_2_COMP = "large-2.zst"
  static let LARGE_COMBO_COMP = "large-combo.zst"


  override static func setUp() {

    let SM2 = "small-2.txt"
    let SM2COMP = "small-2.zst"
    let LG2 = "small-2.txt"
    let LG2COMP = "small-2.zst"
    let TMP_FILENAMES = [SM2, SM2COMP, LG2, LG2COMP]

    defer {
      for fn in TMP_FILENAMES {
        try? FileManager.default.removeItem(atPath: fn)  
      }
      
    }
    
    createFile(ofSize: 50_000, named: SMALL_1)
    createFile(ofSize: 50_000, named: SM2)
    concatFiles(path1: SMALL_1, path2: SM2, toPath: SMALL_COMBO)

    compressData2Data(inPath: SMALL_1, outPath: SMALL_1_COMP)
    compressData2Data(inPath: SM2, outPath: SM2COMP)
    concatFiles(path1: SMALL_1_COMP, path2: SM2COMP, toPath: SMALL_COMBO_COMP)
    
    createFile(ofSize: 4_500_000, named: LARGE_1)
    createFile(ofSize: 4_500_000, named: LG2)
    concatFiles(path1: LARGE_1, path2: LG2, toPath: LARGE_COMBO)

    compressData2Data(inPath: LARGE_1, outPath: LARGE_1_COMP)
    compressData2Data(inPath: LG2, outPath: LG2COMP)
    concatFiles(path1: LARGE_1_COMP, path2: LG2COMP, toPath: LARGE_COMBO_COMP)
  }

  override static func tearDown() {
    let FILES_TO_DELETE = [SMALL_1, SMALL_1_COMP, SMALL_COMBO, SMALL_COMBO_COMP,
                            LARGE_1, LARGE_1_COMP, LARGE_COMBO, LARGE_COMBO_COMP]
      for fn in FILES_TO_DELETE {
        try? FileManager.default.removeItem(atPath: fn)  
      }

  }

  func test01_small_d2d_2way() {
    let temp_fn = "small-1a.txt"
    decompressData2Data(inPath: Self.SMALL_1_COMP, outPath: temp_fn)
    XCTAssert(compareFiles(path1: temp_fn, path2: Self.SMALL_1), 
                            "Roundtrip small file compression/decompression using Data-to-Data failed.")
    try? FileManager.default.removeItem(atPath: temp_fn)
  }

  func test02_small_s2s_expand() {
    let temp_fn = "small-1b.txt"
    decompressStream2Stream(inPath: Self.SMALL_1_COMP, outPath: temp_fn)
    XCTAssert(compareFiles(path1: temp_fn, path2: Self.SMALL_1),
                            "Small file decompression using Stream-to-Stream failed.")
    try? FileManager.default.removeItem(atPath: temp_fn)
  }

  func test03_small_combo_d2d_expand() {
    let temp_fn = "small-comboa.txt"
    decompressData2Data(inPath: Self.SMALL_COMBO_COMP, outPath: temp_fn)
    XCTAssert(compareFiles(path1: temp_fn, path2: Self.SMALL_COMBO),
                            "Small multi-frame file decompression using Data-to-Data failed.")
    try? FileManager.default.removeItem(atPath: temp_fn)
  }

  func test04_small_combo_s2s_expand() {
    let temp_fn = "small-combob.txt"
    decompressStream2Stream(inPath: Self.SMALL_COMBO_COMP, outPath: temp_fn)
    XCTAssert(compareFiles(path1: temp_fn, path2: Self.SMALL_COMBO),
                            "Small multi-frame file decompression using Stream-to-Stream failed.")
    try? FileManager.default.removeItem(atPath: temp_fn)
  }

  func test05_small_s2s_shrink() {
    let temp_fn1 = "small-1c.zst"
    let temp_fn2 = "small_1c.txt"
    compressStream2Stream(inPath: Self.SMALL_1, outPath: temp_fn1)
    decompressData2Data(inPath: temp_fn1, outPath: temp_fn2)
    XCTAssert(compareFiles(path1: temp_fn2, path2: Self.SMALL_1),
                            "Small file compression using Stream-to-Stream failed.")
    try? FileManager.default.removeItem(atPath: temp_fn1)
    try? FileManager.default.removeItem(atPath: temp_fn2)
  }

  func test06_large_d2d_2way() {
    let temp_fn = "large-1a.txt"
    decompressData2Data(inPath: Self.LARGE_1_COMP, outPath: temp_fn)
    XCTAssert(compareFiles(path1: temp_fn, path2: Self.LARGE_1), 
                            "Roundtrip large file compression/decompression using Data-to-Data failed.")
    try? FileManager.default.removeItem(atPath: temp_fn)
  }

  func test07_large_s2s_expand() {
    let temp_fn = "large-1b.txt"
    decompressStream2Stream(inPath: Self.LARGE_1_COMP, outPath: temp_fn)
    XCTAssert(compareFiles(path1: temp_fn, path2: Self.LARGE_1),
                            "Large file decompression using Stream-to-Stream failed.")
    try? FileManager.default.removeItem(atPath: temp_fn)
  }

  func test08_large_combo_d2d_expand() {
    let temp_fn = "large-comboa.txt"
    decompressData2Data(inPath: Self.LARGE_COMBO_COMP, outPath: temp_fn)
    XCTAssert(compareFiles(path1: temp_fn, path2: Self.LARGE_COMBO),
                            "Large multi-frame file decompression using Data-to-Data failed.")
    try? FileManager.default.removeItem(atPath: temp_fn)
  }

  func test09_large_combo_s2s_expand() {
    let temp_fn = "large-combob.txt"
    decompressStream2Stream(inPath: Self.LARGE_COMBO_COMP, outPath: temp_fn)
    XCTAssert(compareFiles(path1: temp_fn, path2: Self.LARGE_COMBO),
                            "Large multi-frame file decompression using Stream-to-Stream failed.")
    try? FileManager.default.removeItem(atPath: temp_fn)
  }

  func test10_large_s2s_shrink() {
    let temp_fn1 = "large-1c.zst"
    let temp_fn2 = "large_1c.txt"
    compressStream2Stream(inPath: Self.LARGE_1, outPath: temp_fn1)
    decompressData2Data(inPath: temp_fn1, outPath: temp_fn2)
    XCTAssert(compareFiles(path1: temp_fn2, path2: Self.LARGE_1),
                            "Large file compression using Stream-to-Stream failed.")
    try? FileManager.default.removeItem(atPath: temp_fn1)
    try? FileManager.default.removeItem(atPath: temp_fn2)
  }
}
