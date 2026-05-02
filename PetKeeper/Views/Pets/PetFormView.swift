import SwiftUI
import PhotosUI

struct PetFormView: View {
    @StateObject private var viewModel: PetFormViewModel
    @Environment(\.dismiss) private var dismiss

    init(pet: Pet? = nil) {
        _viewModel = StateObject(wrappedValue: PetFormViewModel(pet: pet))
    }

    var body: some View {
        Form {
            photoSection
            Section {
                TextField("宠物名称", text: $viewModel.name)
                TextField("物种（如：豹纹守宫）", text: $viewModel.species)
            }

            Section {
                DatePicker("出生日期", selection: $viewModel.birthDate, displayedComponents: .date)
                DatePicker("到家日期", selection: $viewModel.acquisitionDate, displayedComponents: .date)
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
                            Text(viewModel.isEditing ? "保存修改" : "添加宠物")
                                .fontWeight(.semibold)
                        }
                        Spacer()
                    }
                }
                .disabled(viewModel.name.isEmpty || viewModel.species.isEmpty || viewModel.isLoading)
            }
        }
        .navigationTitle(viewModel.isEditing ? "编辑宠物" : "添加宠物")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: viewModel.selectedPhoto) {
            Task { await viewModel.handlePhotoSelection() }
        }
    }

    private var photoSection: some View {
        Section {
            PhotosPicker(selection: $viewModel.selectedPhoto, matching: .images) {
                HStack {
                    if let data = viewModel.imageData,
                       let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 80, height: 80)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    } else if let url = viewModel.uploadedImageUrl {
                        AsyncImageView(urlString: url)
                            .frame(width: 80, height: 80)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    } else {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(.systemGray6))
                            .frame(width: 80, height: 80)
                            .overlay {
                                Image(systemName: "camera")
                                    .foregroundStyle(.secondary)
                            }
                    }
                    Text("选择照片")
                        .foregroundStyle(Color.forest)
                }
            }
        }
    }
}
