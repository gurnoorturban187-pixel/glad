import Foundation
import Vision

/// Converts Vision body-pose observations into conservative, approximate rep counts.
/// This is an analysis component only; a camera capture pipeline must call process(_:)
/// on each valid VNHumanBodyPoseObservation.
final class PoseRepCounter {
    enum Exercise {
        case squat
        case pushUp
    }

    private enum Phase {
        case ready
        case lowered
    }

    private(set) var repCount = 0
    private var phase: Phase = .ready
    private let exercise: Exercise

    /// Angles are intentionally broad starting thresholds, not medical or coaching advice.
    init(exercise: Exercise) {
        self.exercise = exercise
    }

    func reset() {
        repCount = 0
        phase = .ready
    }

    @discardableResult
    func process(_ observation: VNHumanBodyPoseObservation) -> Int {
        guard let points = try? observation.recognizedPoints(.all) else { return repCount }

        switch exercise {
        case .squat:
            guard
                let hip = bestPoint(.rightHip, .leftHip, in: points),
                let knee = bestPoint(.rightKnee, .leftKnee, in: points),
                let ankle = bestPoint(.rightAnkle, .leftAnkle, in: points),
                let shoulder = bestPoint(.rightShoulder, .leftShoulder, in: points),
                confidence([hip, knee, ankle, shoulder])
            else { return repCount }

            let kneeAngle = angle(a: hip.location, vertex: knee.location, c: ankle.location)
            let torsoAngle = angle(a: shoulder.location, vertex: hip.location, c: knee.location)

            // Require a plausible side-on pose and use broad thresholds to reduce noise.
            guard torsoAngle.isFinite else { return repCount }
            update(lowered: kneeAngle < 105, raised: kneeAngle > 155)

        case .pushUp:
            guard
                let shoulder = bestPoint(.rightShoulder, .leftShoulder, in: points),
                let elbow = bestPoint(.rightElbow, .leftElbow, in: points),
                let wrist = bestPoint(.rightWrist, .leftWrist, in: points),
                let hip = bestPoint(.rightHip, .leftHip, in: points),
                confidence([shoulder, elbow, wrist, hip])
            else { return repCount }

            let elbowAngle = angle(a: shoulder.location, vertex: elbow.location, c: wrist.location)
            guard elbowAngle.isFinite else { return repCount }
            update(lowered: elbowAngle < 95, raised: elbowAngle > 155)
        }

        return repCount
    }

    private func update(lowered: Bool, raised: Bool) {
        switch phase {
        case .ready where lowered:
            phase = .lowered
        case .lowered where raised:
            repCount += 1
            phase = .ready
        default:
            break
        }
    }

    private func bestPoint(
        _ first: VNHumanBodyPoseObservation.JointName,
        _ second: VNHumanBodyPoseObservation.JointName,
        in points: [VNHumanBodyPoseObservation.JointName: VNRecognizedPoint]
    ) -> VNRecognizedPoint? {
        let candidates = [points[first], points[second]].compactMap { $0 }
        return candidates.max { $0.confidence < $1.confidence }
    }

    private func confidence(_ points: [VNRecognizedPoint]) -> Bool {
        points.allSatisfy { $0.confidence >= 0.35 }
    }

    private func angle(
        a: CGPoint,
        vertex: CGPoint,
        c: CGPoint
    ) -> CGFloat {
        let v1 = CGVector(dx: a.x - vertex.x, dy: a.y - vertex.y)
        let v2 = CGVector(dx: c.x - vertex.x, dy: c.y - vertex.y)
        let dot = v1.dx * v2.dx + v1.dy * v2.dy
        let magnitude = hypot(v1.dx, v1.dy) * hypot(v2.dx, v2.dy)
        guard magnitude > 0 else { return .nan }
        let cosine = max(-1, min(1, dot / magnitude))
        return acos(cosine) * 180 / .pi
    }
}
