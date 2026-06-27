import Foundation
import SwiftUI
import UIKit

@MainActor
final class FoodRecordStore: ObservableObject {
    @Published private(set) var records: [FoodRecord] = []
    @Published var transientMessage: String?

    private let recordsFileName = "food-records.json"
    private let imagesDirectoryName = "images"

    init() {
        loadRecords()
    }

    var recentRecords: [FoodRecord] {
        Array(records.sorted { $0.createdAt > $1.createdAt }.prefix(5))
    }

    var shopSummaries: [ShopSummary] {
        let grouped = Dictionary(grouping: records) { $0.displayShopName }
        return grouped.map { name, records in
            ShopSummary(name: name, records: records.sorted { $0.createdAt > $1.createdAt })
        }
        .sorted {
            if $0.name == "未填写店铺" { return false }
            if $1.name == "未填写店铺" { return true }
            return $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    func addRecord(
        foodName: String,
        shopName: String,
        price: String,
        note: String,
        extraNote: String,
        rating: Int,
        image: UIImage?
    ) {
        let imageFileName = saveImage(image)
        let record = FoodRecord(
            foodName: cleaned(foodName),
            shopName: cleaned(shopName),
            price: cleaned(price),
            note: cleaned(note),
            extraNote: cleaned(extraNote),
            rating: rating,
            imageFileName: imageFileName
        )
        records.insert(record, at: 0)
        saveRecords()
        transientMessage = "已记录：\(record.foodName)"
    }

    func updateRecord(
        _ record: FoodRecord,
        foodName: String,
        shopName: String,
        price: String,
        note: String,
        extraNote: String,
        rating: Int,
        image: UIImage?,
        shouldReplaceImage: Bool
    ) {
        guard let index = records.firstIndex(where: { $0.id == record.id }) else { return }

        var updatedRecord = record
        updatedRecord.foodName = cleaned(foodName)
        updatedRecord.shopName = cleaned(shopName)
        updatedRecord.price = cleaned(price)
        updatedRecord.note = cleaned(note)
        updatedRecord.extraNote = cleaned(extraNote)
        updatedRecord.rating = rating

        if shouldReplaceImage {
            let oldImageFileName = updatedRecord.imageFileName
            updatedRecord.imageFileName = saveImage(image)
            deleteImage(named: oldImageFileName)
        }

        records[index] = updatedRecord
        records.sort { $0.createdAt > $1.createdAt }
        saveRecords()
        transientMessage = "已更新：\(updatedRecord.foodName)"
    }

    func searchRecords(query: String) -> [FoodRecord] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let source = records.sorted { $0.createdAt > $1.createdAt }
        guard !trimmed.isEmpty else { return source }

        return source.filter { record in
            record.foodName.localizedCaseInsensitiveContains(trimmed)
            || record.shopName.localizedCaseInsensitiveContains(trimmed)
            || record.note.localizedCaseInsensitiveContains(trimmed)
            || record.extraNote.localizedCaseInsensitiveContains(trimmed)
        }
    }

    func randomRecord(minimumRating: Int = 1) -> FoodRecord? {
        records.filter { $0.rating >= minimumRating }.randomElement()
    }

    func image(for record: FoodRecord) -> UIImage? {
        guard let imageFileName = record.imageFileName else { return nil }
        let url = imagesDirectoryURL.appendingPathComponent(imageFileName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    private func loadRecords() {
        let url = recordsURL
        guard FileManager.default.fileExists(atPath: url.path) else {
            records = []
            return
        }

        do {
            let data = try Data(contentsOf: url)
            records = try JSONDecoder.foodRecordDecoder.decode([FoodRecord].self, from: data)
                .sorted { $0.createdAt > $1.createdAt }
        } catch {
            records = []
            transientMessage = "读取记录失败，已从空列表开始"
        }
    }

    private func saveRecords() {
        do {
            let data = try JSONEncoder.foodRecordEncoder.encode(records)
            try data.write(to: recordsURL, options: [.atomic])
        } catch {
            transientMessage = "保存记录失败：\(error.localizedDescription)"
        }
    }

    private func saveImage(_ image: UIImage?) -> String? {
        guard let image else { return nil }
        do {
            try FileManager.default.createDirectory(
                at: imagesDirectoryURL,
                withIntermediateDirectories: true
            )
            let fileName = "\(UUID().uuidString).jpg"
            let url = imagesDirectoryURL.appendingPathComponent(fileName)
            guard let data = image.jpegData(compressionQuality: 0.82) else { return nil }
            try data.write(to: url, options: [.atomic])
            return fileName
        } catch {
            transientMessage = "保存图片失败：\(error.localizedDescription)"
            return nil
        }
    }

    private func deleteImage(named imageFileName: String?) {
        guard let imageFileName else { return }
        let url = imagesDirectoryURL.appendingPathComponent(imageFileName)
        try? FileManager.default.removeItem(at: url)
    }

    private func cleaned(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var recordsURL: URL {
        documentsDirectory.appendingPathComponent(recordsFileName)
    }

    private var imagesDirectoryURL: URL {
        documentsDirectory.appendingPathComponent(imagesDirectoryName, isDirectory: true)
    }

    private var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}

private extension JSONDecoder {
    static var foodRecordDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}

private extension JSONEncoder {
    static var foodRecordEncoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}
