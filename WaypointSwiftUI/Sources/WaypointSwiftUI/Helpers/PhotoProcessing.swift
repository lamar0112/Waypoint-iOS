import UIKit
import PhotosUI
import SwiftUI

/// Laster inn og krymper bilder før de lagres.
///
/// Et bilde fra en ny iPhone kan være over 10 MB. 1600 piksler på den lengste siden er nok
/// for en telefonskjerm, og det holder databasen liten og appen rask.
enum PhotoProcessing {

    static let maximumPixelLength: CGFloat = 1600
    static let jpegQuality: CGFloat = 0.8

    /// Laster inn bildet brukeren valgte i en `PhotosPicker` og krymper det.
    /// Brukes av både stedsskjemaet og innsjekkingsarket, så de behandler bilder likt.
    /// Gir `nil` hvis det valgte elementet ikke er et bilde vi kan lese.
    static func loadCompressedJPEGData(from photoItem: PhotosPickerItem) async throws -> Data? {
        guard let originalImageData = try await photoItem.loadTransferable(type: Data.self) else {
            return nil
        }

        return compressedJPEGData(from: originalImageData)
    }

    static func compressedJPEGData(from originalImageData: Data) -> Data? {
        guard let originalImage = UIImage(data: originalImageData) else {
            return nil
        }

        let pixelWidth: CGFloat = originalImage.size.width * originalImage.scale
        let pixelHeight: CGFloat = originalImage.size.height * originalImage.scale
        let downscaleFactor: CGFloat = min(1, maximumPixelLength / max(pixelWidth, pixelHeight))

        let targetSize: CGSize = CGSize(width: pixelWidth * downscaleFactor, height: pixelHeight * downscaleFactor)
        let resizedImage: UIImage = originalImage.preparingThumbnail(of: targetSize) ?? originalImage

        return resizedImage.jpegData(compressionQuality: jpegQuality)
    }
}
