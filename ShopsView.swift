import SwiftUI

struct ShopsView: View {
    @EnvironmentObject private var store: FoodRecordStore

    var body: some View {
        List {
            if store.shopSummaries.isEmpty {
                ContentUnavailableView(
                    "还没有店铺",
                    systemImage: "storefront",
                    description: Text("记录食物时填写店铺名，这里会自动聚合。")
                )
            } else {
                ForEach(store.shopSummaries) { summary in
                    NavigationLink {
                        ShopDetailView(summary: summary)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(summary.name)
                                    .font(.headline)
                                Spacer()
                                Text("\(summary.count) 次")
                                    .foregroundStyle(.secondary)
                            }

                            HStack(spacing: 8) {
                                Text("平均 \(summary.averageRatingText) 星")
                                    .font(.subheadline)
                                Text(stars(for: summary.averageRating))
                                    .foregroundStyle(.orange)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationTitle("店铺")
    }

    private func stars(for rating: Double) -> String {
        let rounded = Int(rating.rounded())
        return String(repeating: "★", count: rounded) + String(repeating: "☆", count: max(0, 5 - rounded))
    }
}

private struct ShopDetailView: View {
    let summary: ShopSummary

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(summary.name)
                        .font(.title2.bold())
                    Text("吃过 \(summary.count) 次 · 平均 \(summary.averageRatingText) 星")
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
            }

            Section("记录") {
                ForEach(summary.records) { record in
                    NavigationLink {
                        FoodRecordFormView(startMode: .text, existingRecord: record)
                    } label: {
                        RecordRowView(record: record)
                    }
                }
            }
        }
        .navigationTitle(summary.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
