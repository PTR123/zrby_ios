import SwiftUI
import PhotosUI

struct RecordFormView: View {
    @StateObject private var viewModel: RecordFormViewModel
    @Environment(\.dismiss) private var dismiss

    init(petId: String) {
        _viewModel = StateObject(wrappedValue: RecordFormViewModel(petId: petId))
    }

    private let typeOptions: [(String, String, String)] = [
        ("molt", "蜕皮", "arrow.triangle.2.circlepath"),
        ("feeding", "喂食", "fork.knife"),
        ("weighing", "称重", "scalemass"),
        ("water_change", "换水", "drop"),
        ("treatment", "治疗", "cross.case"),
        ("breeding", "繁殖", "heart"),
        ("other", "其他", "note.text"),
    ]

    var body: some View {
        Form {
            Section {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(typeOptions, id: \.0) { type, label, icon in
                            Button {
                                viewModel.type = type
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: icon)
                                        .font(.title3)
                                    Text(label)
                                        .font(.caption2)
                                }
                                .frame(width: 56, height: 56)
                                .background(viewModel.type == type ? Color.forest : Color(.systemGray6))
                                .foregroundStyle(viewModel.type == type ? .white : .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }

            Section {
                DatePicker("日期", selection: $viewModel.date, displayedComponents: .date)
            }

            Section {
                TextEditor(text: $viewModel.notes)
                    .frame(height: 100)
            } header: {
                Text("备注")
            }

            Section {
                HStack {
                    PhotosPicker(selection: $viewModel.selectedPhoto, matching: .images) {
                        HStack {
                            if let data = viewModel.imageData,
                               let uiImage = UIImage(data: data) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            } else {
                                Image(systemName: "camera")
                                    .frame(width: 60, height: 60)
                                    .background(Color(.systemGray6))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            Text("添加照片")
                                .foregroundStyle(Color.forest)
                        }
                    }
                }
            }

            Section {
                TextField("体重（克）", text: $viewModel.weight)
                    .keyboardType(.decimalPad)
                TextField("体长（厘米）", text: $viewModel.length)
                    .keyboardType(.decimalPad)
            } header: {
                Text("测量数据（可选）")
            }

            if let error = viewModel.errorMessage {
                Section {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.caption)
                }
            }

            Section {
                Button {
                    Task {
                        if await viewModel.save() { dismiss() }
                    }
                } label: {
                    HStack {
                        Spacer()
                        if viewModel.isLoading {
                            ProgressView()
                        } else {
                            Text("保存记录")
                                .fontWeight(.semibold)
                        }
                        Spacer()
                    }
                }
                .disabled(viewModel.isLoading)
            }
        }
        .navigationTitle("添加记录")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: viewModel.selectedPhoto) {
            Task { await viewModel.handlePhotoSelection() }
        }
    }
}
