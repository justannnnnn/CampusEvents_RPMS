//
//  ImageManager.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 16.11.2026.
//

import UIKit

final class ImageManager {

    static let shared = ImageManager()

    private let fileManager = FileManager.default

    private var imagesDirectory: URL {
        let documents = fileManager.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]

        return documents.appendingPathComponent("EventImages")
    }

    private init() {
        try? fileManager.createDirectory(
            at: imagesDirectory,
            withIntermediateDirectories: true
        )
    }

    func save(_ image: UIImage) throws -> String {
        guard let data = image.jpegData(compressionQuality: 0.8) else {
            throw ImageError.conversionFailed
        }

        let filename = "\(UUID().uuidString).jpg"
        let fileURL = imagesDirectory.appendingPathComponent(filename)

        try data.write(to: fileURL, options: .atomic)

        ImageCache.shared.setImage(image, forKey: filename)

        return filename
    }

    func load(_ filename: String?) -> UIImage? {
        guard let filename, !filename.isEmpty else {
            return nil
        }

        if let cached = ImageCache.shared.image(forKey: filename) {
            return cached
        }

        let fileURL = imagesDirectory.appendingPathComponent(filename)

        guard let image = UIImage(contentsOfFile: fileURL.path) else {
            return nil
        }

        ImageCache.shared.setImage(image, forKey: filename)
        return image
    }

    func delete(_ filename: String?) {
        guard let filename, !filename.isEmpty else {
            return
        }

        let fileURL = imagesDirectory.appendingPathComponent(filename)
        try? fileManager.removeItem(at: fileURL)
        ImageCache.shared.removeImage(forKey: filename)
    }
}

enum ImageError: LocalizedError {
    case conversionFailed

    var errorDescription: String? {
        "Не удалось обработать изображение"
    }
}
