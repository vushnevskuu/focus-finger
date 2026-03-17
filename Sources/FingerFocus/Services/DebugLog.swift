import Foundation

// #region agent log
func dbg(_ msg: String, _ data: [String: Any] = [:], hyp: String = "", file: String = #file, line: Int = #line) {
    let loc = "\(URL(fileURLWithPath: file).lastPathComponent):\(line)"
    let entry: [String: Any] = [
        "sessionId": "d46efb",
        "timestamp": Int(Date().timeIntervalSince1970 * 1000),
        "location": loc,
        "message": msg,
        "data": data,
        "hypothesisId": hyp
    ]
    guard let jd = try? JSONSerialization.data(withJSONObject: entry),
          let js = String(data: jd, encoding: .utf8) else { return }
    let p = "/Users/vishnevsky/Desktop/ни-ни/.cursor/debug-d46efb.log"
    let line = js + "\n"
    if let h = FileHandle(forWritingAtPath: p) {
        h.seekToEndOfFile()
        h.write(line.data(using: .utf8)!)
        h.closeFile()
    } else {
        FileManager.default.createFile(atPath: p, contents: line.data(using: .utf8))
    }
}
// #endregion
