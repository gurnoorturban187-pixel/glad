import AVFoundation
import Combine
import Foundation
import Vision

/// Minimal camera-to-Vision bridge. Add NSCameraUsageDescription to the app's
/// Info.plist before using this service on a device.
final class CameraPoseService: NSObject, ObservableObject {
    let session = AVCaptureSession()

    @Published private(set) var repCount = 0
    @Published private(set) var statusMessage = "Camera not started"

    private let videoQueue = DispatchQueue(label: "golem.camera.video")
    private let counter: PoseRepCounter
    private let request = VNDetectHumanBodyPoseRequest()
    private var isConfigured = false

    init(exercise: PoseRepCounter.Exercise) {
        counter = PoseRepCounter(exercise: exercise)
        super.init()
    }

    func start() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureAndStart()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                guard let self else { return }
                if granted {
                    self.configureAndStart()
                } else {
                    DispatchQueue.main.async { self.statusMessage = "Camera permission was not granted" }
                }
            }
        case .denied, .restricted:
            statusMessage = "Enable camera access in Settings to use pose counting"
        @unknown default:
            statusMessage = "Camera access is unavailable"
        }
    }

    func stop() {
        videoQueue.async { [weak self] in
            guard let self else { return }
            if self.session.isRunning { self.session.stopRunning() }
        }
    }

    func resetCount() {
        videoQueue.async { [weak self] in
            guard let self else { return }
            self.counter.reset()
            DispatchQueue.main.async { self.repCount = 0 }
        }
    }

    private func configureAndStart() {
        videoQueue.async { [weak self] in
            guard let self else { return }
            do {
                if !self.isConfigured {
                    try self.configureSession()
                    self.isConfigured = true
                }
                if !self.session.isRunning { self.session.startRunning() }
                DispatchQueue.main.async { self.statusMessage = "Pose tracking active" }
            } catch {
                DispatchQueue.main.async { self.statusMessage = "Could not start camera: \(error.localizedDescription)" }
            }
        }
    }

    private func configureSession() throws {
        session.beginConfiguration()
        session.sessionPreset = .medium

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) else {
            session.commitConfiguration()
            throw CameraError.frontCameraUnavailable
        }

        let input = try AVCaptureDeviceInput(device: camera)
        guard session.canAddInput(input) else {
            session.commitConfiguration()
            throw CameraError.cannotAddInput
        }
        session.addInput(input)

        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        output.setSampleBufferDelegate(self, queue: videoQueue)
        guard session.canAddOutput(output) else {
            session.commitConfiguration()
            throw CameraError.cannotAddOutput
        }
        session.addOutput(output)
        session.commitConfiguration()
    }

    private enum CameraError: LocalizedError {
        case frontCameraUnavailable
        case cannotAddInput
        case cannotAddOutput

        var errorDescription: String? {
            switch self {
            case .frontCameraUnavailable: return "Front camera is unavailable"
            case .cannotAddInput: return "Camera input could not be configured"
            case .cannotAddOutput: return "Camera output could not be configured"
            }
        }
    }
}

extension CameraPoseService: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        do {
            let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .leftMirrored)
            try handler.perform([request])
            guard let observation = request.results?.first else { return }
            let count = counter.process(observation)
            DispatchQueue.main.async { self.repCount = count }
        } catch {
            // A dropped or temporarily unprocessable frame should not stop capture.
        }
    }
}
