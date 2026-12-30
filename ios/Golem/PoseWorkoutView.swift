import SwiftUI
import AVFoundation
import UIKit

struct PoseWorkoutView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var camera: CameraPoseService
    @State private var savedCount = 0

    init(exercise: PoseRepCounter.Exercise) {
        _camera = StateObject(wrappedValue: CameraPoseService(exercise: exercise))
    }

    var body: some View {
        VStack(spacing: 18) {
            Text("LIVE REP ESTIMATE").font(.caption.bold()).tracking(2).foregroundStyle(.mint)
            Text("\(camera.repCount)").font(.system(size: 64, weight: .bold, design: .rounded)).monospacedDigit()
            Text(camera.statusMessage).font(.footnote).foregroundStyle(.secondary)
            CameraPreview(session: camera.session)
                .frame(maxWidth: .infinity).aspectRatio(3 / 4, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 18))
            HStack {
                Button("Start camera") { camera.start() }
                    .buttonStyle(.borderedProminent).tint(.mint).foregroundStyle(.black)
                Button("Reset") { camera.resetCount(); savedCount = 0 }.buttonStyle(.bordered)
                Button("Stop") { camera.stop() }.buttonStyle(.bordered)
            }
            Button("Save \(max(0, camera.repCount - savedCount)) new reps") {
                let newReps = max(0, camera.repCount - savedCount)
                appState.addReps(newReps)
                if newReps > 0 { appState.completeQuest("move5") }
                savedCount = camera.repCount
            }.buttonStyle(.borderedProminent).tint(.mint).foregroundStyle(.black)
                .disabled(camera.repCount <= savedCount)
            Text("Rep estimates can be inaccurate. Keep the area clear, use comfortable movement, and stop if anything feels wrong.")
                .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Spacer()
        }
        .padding().navigationTitle("Pose workout")
        .onDisappear { camera.stop() }
    }
}

private struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        uiView.previewLayer.session = session
    }
}

private final class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}