import SwiftUI
import VLCKit

final class PlayerModel: ObservableObject {
    let player = VLCMediaPlayer()
    @Published var delaySeconds: Double = 0
    @Published var isPlaying = false

    func play(video: String, audio: String) {
        let v = video.trimmingCharacters(in: .whitespacesAndNewlines)
        let a = audio.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let videoURL = URL(string: v), !a.isEmpty else { return }

        let media = VLCMedia(url: videoURL)
        // إضافة مصدر الصوت الخارجي
        media.addOption(":input-slave=\(a)")
        player.media = media
        player.play()
        isPlaying = true
        applyDelay()
    }

    func stop() {
        player.stop()
        isPlaying = false
    }

    func applyDelay() {
        // القيمة تُحسب بالميكروثانية
        player.currentAudioPlaybackDelay = Int(delaySeconds * 1_000_000)
    }
}

struct VideoView: UIViewRepresentable {
    let model: PlayerModel

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .black
        model.player.drawable = view
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

struct ContentView: View {
    @StateObject private var model = PlayerModel()
    @State private var videoURL = ""
    @State private var audioURL = ""

    var body: some View {
        VStack(spacing: 12) {
            if model.isPlaying {
                VideoView(model: model)
                    .frame(height: 260)

                VStack(alignment: .leading) {
                    Text("تأخير الصوت: \(model.delaySeconds, specifier: "%.1f") ثانية")
                    Slider(value: $model.delaySeconds, in: -10...10, step: 0.1) { _ in
                        model.applyDelay()
                    }
                }
                .padding(.horizontal)

                Button("إيقاف") { model.stop() }
                    .buttonStyle(.borderedProminent)
            } else {
                TextField("رابط الفيديو", text: $videoURL)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .keyboardType(.URL)
                TextField("رابط الصوت", text: $audioURL)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .keyboardType(.URL)
                Button("تشغيل") {
                    model.play(video: videoURL, audio: audioURL)
                }
                .buttonStyle(.borderedProminent)
            }
            Spacer()
        }
        .padding()
    }
}
