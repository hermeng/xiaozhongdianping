import SwiftUI

struct RecordsView: View {
    @EnvironmentObject private var store: FoodRecordStore
    @State private var isShowingRecordForm = false

    private var records: [FoodRecord] {
        store.records.sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        List {
            if records.isEmpty {
                ContentUnavailableView {
                    Label("还没有记录", systemImage: "fork.knife.circle")
                } description: {
                    Text("点右上角的加号添加第一条。")
                } actions: {
                    Button("新增记录") {
                        isShowingRecordForm = true
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                ForEach(records) { record in
                    NavigationLink {
                        FoodRecordFormView(startMode: .text, existingRecord: record)
                    } label: {
                        RecordRowView(record: record)
                    }
                }
            }
        }
        .navigationTitle("记录")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isShowingRecordForm = true
                } label: {
                    Label("新增记录", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $isShowingRecordForm) {
            NavigationStack {
                FoodRecordFormView(startMode: .text)
            }
            .environmentObject(store)
        }
    }
}
