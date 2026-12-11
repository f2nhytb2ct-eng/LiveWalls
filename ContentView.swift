
import SwiftUI
import PhotosUI
import AVKit
import CoreTransferable
import UniformTypeIdentifiers

// MARK: - Video model

struct WallpaperVideo: Identifiable {
    let id = UUID()
    let url: URL

    var name: String {
        url.deletingPathExtension().lastPathComponent
    }
}

// MARK: - Video import

struct ImportedMovie: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            SentTransferredFile(movie.url)
        } importing: { received in
            let folder = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask
            )[0].appendingPathComponent("LiveWalls", isDirectory: true)

            try FileManager.default.createDirectory(
                at: folder,
                withIntermediateDirectories: true
            )

            let filename = UUID().uuidString + ".mov"
            let destination = folder.appendingPathComponent(filename)

            try FileManager.default.copyItem(
                at: received.file,
                to: destination
            )

            return ImportedMovie(url: destination)
        }
    }
}

// MARK: - Main screen

struct ContentView: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var videos: [WallpaperVideo] = []
    @State private var selectedVideo: WallpaperVideo?
    @State private var isImporting = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                Color(uiColor: .systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        header

                        importButton

                        if videos.isEmpty {
                            emptyLibrary
                        } else {
                            library
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("LiveWalls")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    PhotosPicker(
                        selection: $selectedItem,
                        matching: .videos
                    ) {
                        Image(systemName: "plus")
                            .font(.headline)
                    }
                }
            }
            .onAppear {
                loadLibrary()
            }
            .onChange(of: selectedItem) { _, item in
                guard let item else { return }

                Task {
                    await importVideo(item)
                }
            }
            .sheet(item: $selectedVideo) { video in
                VideoDetailView(
                    video: video,
                    onDelete: {
                        deleteVideo(video)
                    }
                )
            }
            .alert(
                "Ошибка",
                isPresented: Binding(
                    get: { errorMessage != nil },
                    set: { if !$0 { errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Твои живые обои")
                .font(.largeTitle.bold())

            Text("Создавай коллекцию видео для будущих обоев.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }

    private var importButton: some View {
        PhotosPicker(
            selection: $selectedItem,
            matching: .videos
        ) {
            HStack(spacing: 14) {
                Image(systemName: "video.badge.plus")
                    .font(.system(size: 28))

                VStack(alignment: .leading, spacing: 4) {
                    Text("Добавить видео")
                        .font(.headline)

                    Text("Выбрать видео из галереи")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .disabled(isImporting)
    }

    private var emptyLibrary: some View {
        VStack(spacing: 12) {
            Image(systemName: "rectangle.stack")
                .font(.system(size: 45))
                .foregroundStyle(.secondary)

            Text("Библиотека пока пуста")
                .font(.headline)

            Text("Добавь первое видео, чтобы начать.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 55)
    }

    private var library: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Моя библиотека")
                    .font(.title2.bold())

                Spacer()

                Text("\(videos.count)")
                    .foregroundStyle(.secondary)
            }

            LazyVStack(spacing: 12) {
                ForEach(videos) { video in
                    Button {
                        selectedVideo = video
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "play.rectangle.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(.blue)
                                .frame(width: 55, height: 55)
                                .background(.blue.opacity(0.10))
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                            VStack(alignment: .leading, spacing: 5) {
                                Text(video.name)
                                    .font(.headline)
                                    .lineLimit(1)
                                    .foregroundStyle(.primary)

                                Text("Видео • LiveWalls")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(.regularMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Import

    @MainActor
    private func importVideo(_ item: PhotosPickerItem) async {
        isImporting = true
        defer {
            isImporting = false
            selectedItem = nil
        }

        do {
            guard let movie = try await item.loadTransferable(
                type: ImportedMovie.self
            ) else {
                errorMessage = "Не удалось получить видео."
                return
            }

            videos.insert(
                WallpaperVideo(url: movie.url),
                at: 0
            )
        } catch {
            errorMessage = "Не удалось импортировать видео: \(error.localizedDescription)"
        }
    }

    // MARK: - Library

    private func loadLibrary() {
        let folder = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0].appendingPathComponent("LiveWalls", isDirectory: true)

        do {
            try FileManager.default.createDirectory(
                at: folder,
                withIntermediateDirectories: true
            )

            let files = try FileManager.default.contentsOfDirectory(
                at: folder,
                includingPropertiesForKeys: nil
            )

            videos = files
                .filter {
                    ["mov", "mp4", "m4v"].contains(
                        $0.pathExtension.lowercased()
                    )
                }
                .map { WallpaperVideo(url: $0) }
                .sorted {
                    $0.name > $1.name
                }
        } catch {
            errorMessage = "Не удалось открыть библиотеку."
        }
    }

    private func deleteVideo(_ video: WallpaperVideo) {
        do {
            try FileManager.default.removeItem(at: video.url)
            videos.removeAll { $0.url == video.url }
            selectedVideo = nil
        } catch {
            errorMessage = "Не удалось удалить видео."
        }
    }
}

// MARK: - Video screen

struct VideoDetailView: View {
    let video: WallpaperVideo
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if let player {
                    VideoPlayer(player: player)
                        .frame(maxHeight: 420)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                } else {
                    ProgressView()
                }

                Text(video.name)
                    .font(.headline)
                    .lineLimit(2)

                ShareLink(item: video.url) {
                    Label("Экспортировать видео", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                Button(role: .destructive) {
                    player?.pause()
                    onDelete()
                    dismiss()
                } label: {
                    Label("Удалить видео", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .navigationTitle("Просмотр")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                let newPlayer = AVPlayer(url: video.url)
                player = newPlayer
                newPlayer.play()
            }
            .onDisappear {
                player?.pause()
            }
        }
    }
}
