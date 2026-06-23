import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var store: FoodRecordStore
    @State private var query = ""

    private var results: [FoodRecord] {
        store.searchRecords(query: query)
    }

    var body: some View {
        List {
            if results.isEmpty {
                ContentUnavailableView(
                    "没有找到记录",
                    systemImage: "magnifyingglass",
                    description: Text("试试搜索食物名、店铺名或备注。")
                )
            } else {
                ForEach(results) { record in
                    NavigationLink {
                        FoodRecordFormView(startMode: .text, existingRecord: record)
                    } label: {
                        RecordRowView(record: record)
                    }
                }
            }
        }
        .navigationTitle("搜索")
        .searchable(text: $query, prompt: "食物名、店铺名或备注")
    }
}
