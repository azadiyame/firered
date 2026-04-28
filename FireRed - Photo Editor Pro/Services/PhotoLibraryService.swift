import Foundation
import Photos
import UIKit

// Saves edited results to the user's iPhone Photos library so they survive
// app deletion / reinstall.
@MainActor
final class PhotoLibraryService {
    static let shared = PhotoLibraryService()

    enum SaveResult {
        case saved(localIdentifier: String?)
        case denied
        case failed(String)
    }

    func save(_ image: UIImage, albumName: String = "FireRed") async -> SaveResult {
        let status = await requestAuthorization()
        guard status == .authorized || status == .limited else { return .denied }

        do {
            var identifier: String?
            try await PHPhotoLibrary.shared().performChanges {
                let req = PHAssetCreationRequest.forAsset()
                if let data = image.pngData() {
                    req.addResource(with: .photo, data: data, options: nil)
                } else if let data = image.jpegData(compressionQuality: 0.95) {
                    req.addResource(with: .photo, data: data, options: nil)
                }
                identifier = req.placeholderForCreatedAsset?.localIdentifier
            }
            return .saved(localIdentifier: identifier)
        } catch {
            return .failed(error.localizedDescription)
        }
    }

    private func requestAuthorization() async -> PHAuthorizationStatus {
        await withCheckedContinuation { (cont: CheckedContinuation<PHAuthorizationStatus, Never>) in
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
                cont.resume(returning: status)
            }
        }
    }
}
