import SwiftUI

struct PetDetailView: View {
    let petId: String
    @StateObject private var viewModel = PetDetailViewModel()
    @State private var showEditPet = false
    @State private var showAddRecord = false
    @State private var showDeleteConfirm = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let pet = viewModel.pet {
                    header(pet)
                    actionButtons
                    if viewModel.records.isEmpty {
                        noRecordsView
                    } else {
                        recordTimeline
                    }
                }
            }
        }
        .navigationTitle(viewModel.pet?.name ?? "宠物详情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button { showEditPet = true } label: { Label("编辑", systemImage: "pencil") }
                    Button(role: .destructive) { showDeleteConfirm = true } label: { Label("删除", systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .task { await viewModel.load(id: petId) }
        .refreshable { await viewModel.load(id: petId) }
        .sheet(isPresented: $showEditPet) {
            if let pet = viewModel.pet {
                NavigationStack {
                    PetFormView(pet: pet)
                }
            }
        }
        .sheet(isPresented: $showAddRecord) {
            NavigationStack {
                RecordFormView(petId: petId)
            }
        }
        .alert("确认删除", isPresented: $showDeleteConfirm) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                Task {
                    await viewModel.deletePet()
                    dismiss()
                }
            }
        } message: {
            Text("确定要删除这只宠物吗？所有记录将一并删除。")
        }
    }

    private func header(_ pet: Pet) -> some View {
        VStack(spacing: 12) {
            AsyncImageView(urlString: pet.image)
                .frame(height: 200)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)

            VStack(spacing: 4) {
                Text(pet.name)
                    .font(.title2)
                    .fontWeight(.bold)
                Text(pet.species)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 16) {
                    if let bd = pet.birthDate.parsedDate {
                        labelView(icon: "calendar", text: "出生: \(bd.formattedDate)")
                    }
                    if let ad = pet.acquisitionDate.parsedDate {
                        labelView(icon: "heart", text: "到家: \(ad.formattedDate)")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
    }

    private func labelView(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
            Text(text)
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 16) {
            Button { showAddRecord = true } label: {
                Label("添加记录", systemImage: "plus.circle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.forest)

            Button { showEditPet = true } label: {
                Label("编辑", systemImage: "pencil")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .font(.subheadline)
        .padding(.horizontal)
    }

    private var noRecordsView: some View {
        ContentUnavailableView(
            "暂无记录",
            systemImage: "note.text",
            description: Text("点击\"添加记录\"开始记录宠物养护情况")
        )
        .padding(.top, 20)
    }

    private var recordTimeline: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("养护记录")
                .font(.headline)
                .padding(.horizontal)

            ForEach(viewModel.groupedRecords, id: \.0) { date, records in
                VStack(alignment: .leading, spacing: 8) {
                    Text(date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)

                    ForEach(records) { record in
                        recordRow(record)
                    }
                }
            }
        }
    }

    private func recordRow(_ record: Record) -> some View {
        HStack(spacing: 12) {
            Image(systemName: record.typeIcon)
                .font(.title3)
                .foregroundStyle(Color.forest)
                .frame(width: 36, height: 36)
                .background(Color.forestLight)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(record.typeLabel)
                    .font(.subheadline)
                    .fontWeight(.medium)
                if let notes = record.notes {
                    Text(notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                if let weight = record.weight {
                    Text("\(weight)g")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if let length = record.length {
                    Text("\(length)cm")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if record.image != nil {
                AsyncImageView(urlString: record.image)
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .shadow(color: .black.opacity(0.04), radius: 3, y: 1)
        .padding(.horizontal)
    }
}
