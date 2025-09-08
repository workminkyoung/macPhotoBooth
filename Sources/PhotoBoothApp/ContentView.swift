import SwiftUI

struct ContentView: View {
	@State private var isFullscreen: Bool = false
	@State private var lastCapturedImage: NSImage? = nil
	@StateObject private var cameraService = CameraService()

	var body: some View {
		VStack(spacing: 0) {
			HStack {
				Text("PhotoBooth")
					.font(.title2)
					.bold()
				Spacer()
				Button(action: toggleFullscreen) {
					Image(systemName: isFullscreen ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right")
				}
			}
			.padding(12)

			ZStack {
				Color.black.opacity(0.85)
				RoundedRectangle(cornerRadius: 12)
					.stroke(Color.white.opacity(0.2), lineWidth: 1)
					.background(
						RoundedRectangle(cornerRadius: 12).fill(Color.black.opacity(0.6))
					)
					.overlay(
						Group {
							if let image = lastCapturedImage {
								Image(nsImage: image)
									.resizable()
									.scaledToFit()
							} else {
								CameraPreviewView(session: cameraService.session)
							}
						}
					)
					.padding(16)
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity)

			HStack(spacing: 16) {
				Button(action: capture) {
					Label("촬영", systemImage: "camera.circle.fill")
				}
				.buttonStyle(.borderedProminent)

				Button(action: save) {
					Label("저장", systemImage: "square.and.arrow.down")
				}
				.buttonStyle(.bordered)
			}
			.padding(16)
		}
		.onAppear { cameraService.start() }
		.onDisappear { cameraService.stop() }
	}

	private func toggleFullscreen() {
		if let window = NSApp.keyWindow ?? NSApp.windows.first {
			window.toggleFullScreen(nil)
			isFullscreen.toggle()
		}
	}

	private func capture() {
		cameraService.capturePhoto { image in
			lastCapturedImage = image
		}
	}

	private func save() {
		guard let image = lastCapturedImage else { return }
		let panel = NSSavePanel()
		panel.allowedContentTypes = [.jpeg, .png]
		panel.nameFieldStringValue = "PhotoBooth_\(Int(Date().timeIntervalSince1970)).jpg"
		if panel.runModal() == .OK, let url = panel.url {
			if let tiff = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff), let data = bitmap.representation(using: .jpeg, properties: [:]) {
				try? data.write(to: url)
			}
		}
	}
}

#Preview {
	ContentView()
} 