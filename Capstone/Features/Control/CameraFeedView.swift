import Observation
import SwiftUI
import UIKit

@MainActor
@Observable
final class CameraStream {
    private(set) var frame: UIImage?
    private(set) var failure: String?
    @ObservationIgnored private var socket: URLSessionWebSocketTask?

    func start(makeSocket: () throws -> URLSessionWebSocketTask) {
        guard socket == nil else { return }
        failure = nil
        do {
            let connection = try makeSocket()
            socket = connection
            Task { await receiveFrames(from: connection) }
        } catch {
            failure = "The Raspberry Pi address is invalid."
        }
    }

    func stop() {
        let connection = socket
        socket = nil
        frame = nil
        failure = nil
        connection?.cancel(with: .goingAway, reason: nil)
    }

    private func receiveFrames(from connection: URLSessionWebSocketTask) async {
        defer { connection.cancel(with: .goingAway, reason: nil) }
        do {
            while socket === connection {
                let message = try await connection.receive()
                guard socket === connection else { return }
                if case .data(let data) = message, let image = UIImage(data: data) {
                    frame = image
                }
            }
        } catch {
            guard socket === connection else { return }
            socket = nil
            frame = nil
            if let reason = connection.closeReason,
               let text = String(data: reason, encoding: .utf8), !text.isEmpty {
                failure = text
            } else {
                failure = "Could not open the camera. Check the Pi’s Wi-Fi connection or access key."
            }
        }
    }
}

struct CameraFrameView: View {
    let frame: UIImage?
    let fillsFrame: Bool

    var body: some View {
        GeometryReader { geometry in
            Color.black
                .overlay {
                    if let frame {
                        Image(uiImage: frame)
                            .resizable()
                            .aspectRatio(contentMode: fillsFrame ? .fill : .fit)
                            .frame(width: geometry.size.width, height: geometry.size.height)
                    }
                }
                .clipped()
        }
        .accessibilityHidden(true)
    }
}

struct CameraFeedView: View {
    let title: String
    let camera: CameraStream
    @Binding var accessKey: String
    let onRetry: () -> Void
    let onClose: () -> Void

    @State private var fillsFrame = false
    @State private var enteredKey = ""
    @State private var isEnteringKey = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: DesignSystem.Spacing.space3) {
                Text(title)
                    .typography(.headline)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Button(fillsFrame ? "Fit" : "Fill") { fillsFrame.toggle() }
                    .accessibilityHint("Changes how the video fits the screen")
                Button("Done", action: onClose)
                    .fontWeight(.semibold)
            }
            .padding(.horizontal, DesignSystem.Spacing.space4)
            .frame(minHeight: 48)

            CameraFrameView(frame: camera.frame, fillsFrame: fillsFrame)
                .overlay {
                    if camera.frame == nil {
                        streamStatus
                    }
                }
                .accessibilityIdentifier("expanded-camera-frame")
        }
        .foregroundStyle(.white)
        .tint(.white)
        .background { Color.black.ignoresSafeArea() }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $isEnteringKey) {
            accessKeyForm
                .presentationDetents([.medium])
        }
    }

    @ViewBuilder private var streamStatus: some View {
        if let failure = camera.failure {
            VStack(spacing: DesignSystem.Spacing.space3) {
                Text(failure)
                    .multilineTextAlignment(.center)
                Button("Retry", action: onRetry)
                    .buttonStyle(.bordered)
                Button(accessKey.isEmpty ? "Use access key" : "Change access key") {
                    enteredKey = ""
                    isEnteringKey = true
                }
                .buttonStyle(.bordered)
            }
            .padding(DesignSystem.Spacing.space4)
        } else {
            ProgressView("Connecting to camera…")
        }
    }

    private var accessKeyForm: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.space3) {
            Text("Camera access key").typography(.headline)
            SecureField("Camera access key", text: $enteredKey)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .onSubmit(applyKey)
            HStack {
                Button("Connect camera", action: applyKey)
                    .buttonStyle(.borderedProminent)
                    .disabled(cleanKey.isEmpty)
                Button("Cancel") { isEnteringKey = false }
                    .buttonStyle(.bordered)
            }
            Spacer()
        }
        .padding(DesignSystem.Spacing.space4)
    }

    private var cleanKey: String {
        enteredKey.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func applyKey() {
        guard !cleanKey.isEmpty else { return }
        if accessKey == cleanKey {
            onRetry()
        } else {
            accessKey = cleanKey
        }
        enteredKey = ""
        isEnteringKey = false
    }
}
