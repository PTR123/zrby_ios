import SwiftUI

struct AsyncImageView: View {
    let urlString: String?
    @State private var loadedImage: UIImage?
    @State private var isLoading = false

    var body: some View {
        Group {
            if let image = loadedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else if isLoading {
                Rectangle()
                    .fill(Color(.systemGray6))
                    .overlay { ProgressView() }
            } else {
                Rectangle()
                    .fill(Color(.systemGray6))
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundStyle(.secondary)
                    }
            }
        }
        .task(id: urlString) { await loadImage() }
    }

    private func loadImage() async {
        guard let urlString, let url = URL(string: urlString) else { return }
        isLoading = true

        let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad)
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            loadedImage = UIImage(data: data)
        } catch {
            loadedImage = nil
        }
        isLoading = false
    }
}
