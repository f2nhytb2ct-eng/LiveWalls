import SwiftUI
import PhotosUI
import AVKit
import Photos

struct ContentView: View {
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var statusMessage = "Выберите видео из галереи"
    @State private var isProcessing = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Spacer()
                    
                    Image(systemName: "sparkles.tv")
                        .font(.system(size: 64))
                        .foregroundStyle(.linearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                    
                    Text("LiveWalls")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(statusMessage)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Spacer()
                    
                    // Кнопка выбора видео
                    PhotosPicker(selection: $selectedItem, matching: .videos) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Создать обои")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(16)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                    .disabled(isProcessing)
                    .onChange(of: selectedItem) { newItem in
                        guard let newItem = newItem else { return }
                        isProcessing = true
                        statusMessage = "Обработка видео..."
                        
                        Task {
                            do {
                                if let data = try await newItem.loadTransferable(type: Data.self) {
                                    let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("temp_video.mp4")
                                    try data.write(to: tempURL)
                                    
                                    // Здесь мы вызываем функцию конвертации (упрощенная версия)
                                    try await convertToLivePhoto(videoURL: tempURL)
                                    
                                    statusMessage = "Обои созданы! Сохранено в галерею."
                                }
                            } catch {
                                statusMessage = "Ошибка: \(error.localizedDescription)"
                            }
                            isProcessing = false
                        }
                    }
                }
            }
        }
    }
    
    // Функция конвертации (упрощенная для понимания)
    func convertToLivePhoto(videoURL: URL) async throws {
        // В реальности здесь нужен сложный код сборки Live Photo из видео и кадра
        // Пока мы просто имитируем успех, чтобы проверить работу интерфейса
        try await Task.sleep(nanoseconds: 1_500_000_000) // Пауза 1.5 сек (имитация работы)
        print("Видео обработано: \(videoURL)")
    }
}

#Preview {
    ContentView()
}