// Reads a (possibly scanned) PDF with macOS's built-in text recognition
// (Vision) and prints JSON: one object per page with text lines and their
// boxes in page points, origin top-left. Used by publish.dart.
//
// Usage: swift tools/calendar/ocr_pdf.swift <file.pdf>

import AppKit
import Foundation
import PDFKit
import Vision

let args = CommandLine.arguments
guard args.count == 2, let doc = PDFDocument(url: URL(fileURLWithPath: args[1])) else {
    FileHandle.standardError.write("usage: swift ocr_pdf.swift <file.pdf>\n".data(using: .utf8)!)
    exit(2)
}

let scale: CGFloat = 3 // scans have small print: render sharper
var pages: [[String: Any]] = []

for i in 0..<doc.pageCount {
    guard let page = doc.page(at: i) else { continue }
    // Respect the page's rotation flag (scanned circulars are often stored
    // landscape with /Rotate 90): thumbnail() returns the page upright.
    let raw = page.bounds(for: .mediaBox)
    let rotated = page.rotation % 180 != 0
    let box = CGRect(
        x: 0, y: 0,
        width: rotated ? raw.height : raw.width,
        height: rotated ? raw.width : raw.height
    )
    let thumb = page.thumbnail(
        of: CGSize(width: box.width * scale, height: box.height * scale),
        for: .mediaBox
    )
    guard let image = thumb.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        continue
    }

    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = false // keep dates like 05.10.2026 as-is
    request.recognitionLanguages = ["en-US"]
    try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])

    var runs: [[String: Any]] = []
    for obs in request.results ?? [] {
        guard let text = obs.topCandidates(1).first?.string else { continue }
        // Vision boxes are normalised with origin bottom-left.
        let b = obs.boundingBox
        runs.append([
            "x": Double(b.minX * box.width),
            "y": Double((1 - b.maxY) * box.height),
            "w": Double(b.width * box.width),
            "h": Double(b.height * box.height),
            "t": text,
        ])
    }
    pages.append([
        "page": i + 1,
        "width": Double(box.width),
        "height": Double(box.height),
        "runs": runs,
    ])
}

let data = try JSONSerialization.data(withJSONObject: pages, options: [.prettyPrinted, .sortedKeys])
FileHandle.standardOutput.write(data)
