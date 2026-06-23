import Foundation

struct FoodRecord: Identifiable, Codable, Equatable {
    let id: UUID
    var foodName: String
    var shopName: String
    var price: String
    var note: String
    var rating: Int
    var imageFileName: String?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        foodName: String,
        shopName: String,
        price: String,
        note: String,
        rating: Int,
        imageFileName: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.foodName = foodName
        self.shopName = shopName
        self.price = price
        self.note = note
        self.rating = rating
        self.imageFileName = imageFileName
        self.createdAt = createdAt
    }

    var displayShopName: String {
        let trimmed = shopName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "未填写店铺" : trimmed
    }

    var starText: String {
        String(repeating: "★", count: rating) + String(repeating: "☆", count: max(0, 5 - rating))
    }
}

struct ShopSummary: Identifiable {
    let name: String
    let records: [FoodRecord]

    var id: String { name }
    var count: Int { records.count }
    var averageRating: Double {
        guard !records.isEmpty else { return 0 }
        let total = records.reduce(0) { $0 + $1.rating }
        return Double(total) / Double(records.count)
    }

    var averageRatingText: String {
        String(format: "%.1f", averageRating)
    }
}
