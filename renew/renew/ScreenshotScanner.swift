import UIKit
import Vision

// Reads the text in a picture using Apple's Vision framework.
// Everything happens on the iPhone. Nothing is uploaded anywhere.
enum ScreenshotScanner {
    
    // Returns every line of text found in the image, top to bottom.
    // @concurrent runs this in the background, so the app doesn't freeze while it reads.
    @concurrent
    nonisolated static func readText(from image: UIImage) async -> [String] {
        // Vision works with CGImage, a lower-level version of the picture
        guard let cgImage = image.cgImage else { return [] }
        
        // 1. Make a "recognize text" request
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate      // slower but better than .fast
        request.usesLanguageCorrection = true     // fixes small spelling mistakes
        
        // 2. Run the request on our image
        let handler = VNImageRequestHandler(cgImage: cgImage)
        do {
            try handler.perform([request])
        } catch {
            return []                             // something went wrong: no text
        }
        
        // 3. Collect the best guess for each line of text
        var lines: [String] = []
        for observation in request.results ?? [] {
            if let bestGuess = observation.topCandidates(1).first {
                lines.append(bestGuess.string)
            }
        }
        return lines
    }
}
