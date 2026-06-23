import SwiftUI
import UIKit

struct FoodRecordFormView: View {
    enum StartMode {
        case camera
        case text
    }

    @EnvironmentObject private var store: FoodRecordStore
    @Environment(\.dismiss) private var dismiss

    let startMode: StartMode

    @State private var foodName = ""
    @State private var shopName = ""
    @State private var price = ""
    @State private var note = ""
    @State private var rating = 0
    @State private var selectedImage: UIImage?
    @State private var imagePickerSource: UIImagePickerController.SourceType = .photoLibrary
    @State private var isShowingImagePicker = false
    @State private var validationMessage: String?
    @State private var hasAttemptedInitialCamera = false

    var body: some View {
        Form {
            Section("照片") {
                imagePreview

                HStack {
                    Button {
                        openImagePicker(.camera)
                    } label: {
                        Label("拍照", systemImage: "camera")
                    }
                    .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))

                    Button {
                        openImagePicker(.photoLibrary)
                    } label: {
                        Label("从相册选择", systemImage: "photo")
                    }
                }
            }

            Section("吃了什么") {
                TextField("食物名称（必填）", text: $foodName)
                TextField("店铺名称", text: $shopName)
                TextField("价格，例如 28 或 ¥28", text: $price)
                    .keyboardType(.decimalPad)
            }

            Section("评分（必选）") {
                StarRatingView(rating: $rating)
                if rating == 0 {
                    Text("请选择 1 到 5 星")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("个人评价") {
                TextEditor(text: $note)
                    .frame(minHeight: 110)
            }

            if let validationMessage {
                Section {
                    Text(validationMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("记录一餐")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("取消") {
                    dismiss()
                }
            }

            ToolbarItem(placement: .confirmationAction) {
                Button("保存") {
                    save()
                }
            }
        }
        .sheet(isPresented: $isShowingImagePicker) {
            ImagePicker(sourceType: imagePickerSource, image: $selectedImage)
        }
        .task {
            guard !hasAttemptedInitialCamera else { return }
            hasAttemptedInitialCamera = true
            if startMode == .camera {
                openImagePicker(.camera)
            }
        }
    }

    @ViewBuilder
    private var imagePreview: some View {
        if let selectedImage {
            Image(uiImage: selectedImage)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
        } else {
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.orange.opacity(0.12))
                .frame(maxWidth: .infinity)
                .frame(height: 160)
                .overlay {
                    VStack(spacing: 10) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 34))
                        Text("可以给这次吃的东西留一张照片")
                            .font(.subheadline)
                    }
                    .foregroundStyle(.orange)
                }
                .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
        }
    }

    private func openImagePicker(_ sourceType: UIImagePickerController.SourceType) {
        if UIImagePickerController.isSourceTypeAvailable(sourceType) {
            imagePickerSource = sourceType
            isShowingImagePicker = true
            validationMessage = nil
        } else if sourceType == .camera {
            validationMessage = "当前设备不支持相机，可以从相册选择照片或直接文字记录。"
        }
    }

    private func save() {
        let trimmedFoodName = foodName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedFoodName.isEmpty else {
            validationMessage = "请填写食物名称。"
            return
        }
        guard (1...5).contains(rating) else {
            validationMessage = "请选择 1 到 5 星评分。"
            return
        }

        store.addRecord(
            foodName: trimmedFoodName,
            shopName: shopName,
            price: price,
            note: note,
            rating: rating,
            image: selectedImage
        )
        dismiss()
    }
}

struct StarRatingView: View {
    @Binding var rating: Int

    var body: some View {
        HStack(spacing: 10) {
            ForEach(1...5, id: \.self) { value in
                Button {
                    rating = value
                } label: {
                    Image(systemName: value <= rating ? "star.fill" : "star")
                        .font(.title2)
                        .foregroundStyle(.orange)
                        .accessibilityLabel("\(value) 星")
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }
}
