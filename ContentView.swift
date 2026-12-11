import SwiftUI
import PhotosUI
import AVKit

struct ContentView: View {
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedVideoURL: URL? = nil
    @State private var showPlayer = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Темный фон
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Spacer()
                    
                    // Иконка и Заголовок
                    Image(systemName: "sparkles.tv")
                        .font(.system(size: 64))
                        .foregroundStyle(.linearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                    
                    Text("LiveWalls")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Оживи свой экран блокировки")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    // Сетка с превью (пока заглушки)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(0..<3) { index in
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(width: 140, height: 260)
                                    .overlay(
                                        Image(systemName: "photo")
                                            .foregroundColor(.gray)
                                            .font(.largeTitle)
                                    )
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer()
                    
                    // Главная кнопка — Теперь это PhotosPicker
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
                    .onChange(of: selectedItem) { newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                // Временное сохранение видео, чтобы его можно было проиграть
                                let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("temp_video.mp4")
                                try? data.write(to: tempURL)
                                selectedVideoURL = tempURL
                                showPlayer = true
                            }
                        }
                    }
                }
            }
            // Окно для просмотра выбранного видео
            .sheet(isPresented: $showPlayer) {
                if let url = selectedVideoURL {
                    VideoPlayer(player: AVPlayer(url: url))
                        .ignoresSafeArea()
                }
            }
        }
    }
}

#Preview {
    ContentView()
}