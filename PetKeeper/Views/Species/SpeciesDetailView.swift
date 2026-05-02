import SwiftUI

struct SpeciesDetailView: View {
    let speciesId: String
    @StateObject private var viewModel = SpeciesDetailViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let species = viewModel.species {
                    heroImage(species)
                    basicInfo(species)
                    environmentSection(species)
                    if !species.dietArray.isEmpty { dietSection(species) }
                    if !species.substrateArray.isEmpty { substrateSection(species) }
                    if !species.decorArray.isEmpty { decorSection(species) }
                    if !species.lifecycleArray.isEmpty { lifecycleSection(species) }
                } else if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.top, 100)
                }
            }
        }
        .navigationTitle(viewModel.species?.name ?? "物种详情")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load(id: speciesId) }
    }

    private func heroImage(_ species: Species) -> some View {
        AsyncImageView(urlString: species.image)
            .frame(height: 220)
            .clipped()
    }

    private func basicInfo(_ species: Species) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(species.name)
                .font(.title2)
                .fontWeight(.bold)

            Text(species.scientificName)
                .font(.subheadline)
                .italic()
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                labelChip(species.categoryName, color: Color.forest)
                labelChip(species.difficultyLabel, color: species.difficulty == "beginner" ? .green : species.difficulty == "advanced" ? .red : .orange)
                if let lifespan = species.lifespan { labelChip("寿命: \(lifespan)", color: Color.amber) }
            }

            if let origin = species.origin, !origin.isEmpty {
                LabeledContent("产地", value: origin)
            }
            if let feedingFrequency = species.feedingFrequency, !feedingFrequency.isEmpty {
                LabeledContent("喂食频率", value: feedingFrequency)
            }
            if let enclosureSize = species.enclosureSize, !enclosureSize.isEmpty {
                LabeledContent("饲养空间", value: enclosureSize)
            }
        }
        .padding(.horizontal)
    }

    private func environmentSection(_ species: Species) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("环境参数")
                .font(.headline)
                .padding(.horizontal)

            HStack(spacing: 16) {
                if let tMin = species.temperatureMin, let tMax = species.temperatureMax {
                    paramCard(icon: "thermometer", label: "温度", value: "\(tMin)-\(tMax)°C")
                }
                if let hMin = species.humidityMin, let hMax = species.humidityMax {
                    paramCard(icon: "humidity", label: "湿度", value: "\(hMin)-\(hMax)%")
                }
            }
            .padding(.horizontal)
        }
    }

    private func paramCard(icon: String, label: String, value: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color.forest)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.forestLight)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func dietSection(_ species: Species) -> some View {
        tagSection(title: "饮食", items: species.dietArray)
    }

    private func substrateSection(_ species: Species) -> some View {
        tagSection(title: "垫材", items: species.substrateArray)
    }

    private func decorSection(_ species: Species) -> some View {
        tagSection(title: "造景", items: species.decorArray)
    }

    private func tagSection(title: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            FlexibleTagLayout(items: items)
        }
        .padding(.horizontal)
    }

    private func lifecycleSection(_ species: Species) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("生命周期")
                .font(.headline)
            ForEach(Array(species.lifecycleArray.enumerated()), id: \.offset) { index, stage in
                HStack(alignment: .top) {
                    VStack {
                        Circle()
                            .fill(ColorColor.forest)
                            .frame(width: 10, height: 10)
                        if index < species.lifecycleArray.count - 1 {
                            Rectangle()
                                .fill(Color.forest.opacity(0.3))
                                .frame(width: 2)
                                .frame(maxHeight: .infinity)
                        }
                    }
                    Text(stage)
                        .font(.subheadline)
                        .padding(.leading, 8)
                    Spacer()
                }
            }
        }
        .padding(.horizontal)
    }

    private func labelChip(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.caption)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

struct FlexibleTagLayout: View {
    let items: [String]

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(items, id: \.self) { item in
                Text(item)
                    .font(.caption)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(.systemGray6))
                    .clipShape(Capsule())
            }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(subviews: subviews, containerWidth: proposal.width ?? .infinity)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(subviews: subviews, containerWidth: bounds.width)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }

    private func layout(subviews: Subviews, containerWidth: CGFloat) -> (size: CGSize, positions: [CGPoint]) {
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > containerWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x)
        }

        return (CGSize(width: maxX, height: y + rowHeight), positions)
    }
}
