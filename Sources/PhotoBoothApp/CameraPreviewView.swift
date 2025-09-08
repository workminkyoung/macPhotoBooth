import SwiftUI
import AVFoundation

struct CameraPreviewView: NSViewRepresentable {
	let session: AVCaptureSession

	func makeNSView(context: Context) -> NSView {
		let view = NSView()
		let layer = AVCaptureVideoPreviewLayer(session: session)
		layer.videoGravity = .resizeAspectFill
		view.wantsLayer = true
		view.layer = layer
		return view
	}

	func updateNSView(_ nsView: NSView, context: Context) {
		(nsView.layer as? AVCaptureVideoPreviewLayer)?.session = session
	}
} 