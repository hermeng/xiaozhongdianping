import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: FoodRecordStore
    @State private var isShowingRecordForm = false
    @State private var randomRecord: FoodRecord?
    @State private var minimumRandomRating = 1
    @State private var isShowingEmptyRandomAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    heroSection
                    actionGrid
                    recentSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("小众点评")
            .sheet(isPresented: $isShowingRecordForm) {
                NavigationStack {
                    FoodRecordFormView(startMode: .text)
                }
                .environmentObject(store)
            }
            .sheet(item: $randomRecord) { record in
                NavigationStack {
                    RandomRecommendationView(record: record, minimumRating: minimumRandomRating) {
                        randomRecord = store.randomRecord(minimumRating: minimumRandomRating)
                    }
                }
                .environmentObject(store)
            }
            .alert("还没有记录", isPresented: $isShowingEmptyRandomAlert) {
                Button("去记录") {
                    isShowingRecordForm = true
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("先记录几样吃过的东西，再让小众点评帮你随机推荐。")
            }
        }
    }

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("今天吃点什么？")
                .font(.largeTitle.bold())
            Text("把好吃、一般和踩雷都留给自己，下次选择更轻松。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(
            LinearGradient(
                colors: [Color.orange.opacity(0.95), Color.pink.opacity(0.78)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .foregroundStyle(.white)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    private var actionGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            Button {
                isShowingRecordForm = true
            } label: {
                ActionCard(title: "记录", subtitle: "吃前拍一个/写个名字记一下", systemImage: "square.and.pencil", tint: .orange)
            }
            .gridCellColumns(2)

            NavigationLink {
                SearchView()
            } label: {
                ActionCard(title: "搜索", subtitle: "找找吃过的食物或店", systemImage: "magnifyingglass", tint: .purple)
            }

            NavigationLink {
                ShopsView()
            } label: {
                ActionCard(title: "店铺", subtitle: "在这家店吃过些什么", systemImage: "storefront.fill", tint: .green)
            }

            VStack(spacing: 10) {
                Button {
                    if let record = store.randomRecord(minimumRating: minimumRandomRating) {
                        randomRecord = record
                    } else {
                        isShowingEmptyRandomAlert = true
                    }
                } label: {
                    ActionCard(title: "随机一个", subtitle: "从 \(minimumRandomRating) 星以上随机选一个吧", systemImage: "dice.fill", tint: .pink)
                }

                Picker("最低评分", selection: $minimumRandomRating) {
                    ForEach(1...5, id: \.self) { rating in
                        Text("\(rating) 星以上").tag(rating)
                    }
                }
                .pickerStyle(.segmented)
            }
            .gridCellColumns(2)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("最近记录")
                    .font(.title2.bold())
                Spacer()
                Text("\(store.records.count) 条")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if store.recentRecords.isEmpty {
                ContentUnavailableView(
                    "还没有记录",
                    systemImage: "fork.knife.circle",
                    description: Text("点击上面的按钮记录第一顿。")
                )
                .padding(.vertical, 24)
            } else {
                VStack(spacing: 0) {
                    ForEach(store.recentRecords) { record in
                        NavigationLink {
                            FoodRecordFormView(startMode: .text, existingRecord: record)
                        } label: {
                            RecordRowView(record: record)
                        }
                        .buttonStyle(.plain)

                        if record.id != store.recentRecords.last?.id {
                            Divider()
                                .padding(.leading, 70)
                        }
                    }

                    Divider()
                        .padding(.leading, 70)

                    NavigationLink {
                        RecordsView()
                    } label: {
                        HStack {
                            Text("查看全部记录")
                                .font(.subheadline)
                                .foregroundStyle(.orange)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.bold())
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 12)
                        .padding(.leading, 70)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 20))
            }
        }
    }
}

private struct ActionCard: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: systemImage)
                .font(.title2)
                .frame(width: 42, height: 42)
                .background(tint.opacity(0.16))
                .foregroundStyle(tint)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}

private struct RandomRecommendationView: View {
    @EnvironmentObject private var store: FoodRecordStore
    @Environment(\.dismiss) private var dismiss

    let record: FoodRecord
    let minimumRating: Int
    let onReroll: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let image = store.image(for: record) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 260)
                        .clipShape(RoundedRectangle(cornerRadius: 26))
                } else {
                    RoundedRectangle(cornerRadius: 26)
                        .fill(Color.orange.opacity(0.15))
                        .frame(height: 180)
                        .overlay {
                            Image(systemName: "fork.knife")
                                .font(.system(size: 46))
                                .foregroundStyle(.orange)
                        }
                }

                VStack(spacing: 10) {
                    Text("今天可以吃 · \(minimumRating) 星以上")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(record.foodName)
                        .font(.largeTitle.bold())
                    Text(record.displayShopName)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    Text(record.starText)
                        .font(.title3)
                        .foregroundStyle(.orange)
                    if !record.price.isEmpty {
                        Text(record.price)
                            .font(.headline)
                    }
                    if !record.note.isEmpty {
                        Text("“\(record.note)”")
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                            .padding(.top, 6)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(20)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 24))

                Button {
                    onReroll()
                } label: {
                    Label("换一个", systemImage: "arrow.triangle.2.circlepath")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("随机推荐")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("完成") {
                    dismiss()
                }
            }
        }
    }
}
