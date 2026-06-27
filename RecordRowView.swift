import SwiftUI

struct RecordRowView: View {
    @EnvironmentObject private var store: FoodRecordStore
    let record: FoodRecord

    var body: some View {
        HStack(spacing: 12) {
            thumbnail

            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline) {
                    Text(record.foodName)
                        .font(.headline)
                        .lineLimit(1)
                    Spacer()
                    Text(record.starText)
                        .font(.caption)
                        .foregroundStyle(.orange)
                }

                Text(record.displayShopName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    if !record.price.isEmpty {
                        Label(record.price, systemImage: "yensign.circle")
                    }
                    Label(record.createdAt.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                if !record.note.isEmpty {
                    Text(record.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                if !record.extraNote.isEmpty {
                    Label(record.extraNote, systemImage: "link")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let image = store.image(for: record) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 58, height: 58)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        } else {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.orange.opacity(0.15))
                .frame(width: 58, height: 58)
                .overlay {
                    Image(systemName: "fork.knife")
                        .foregroundStyle(.orange)
                }
        }
    }
}
