import Foundation
import AVFoundation
import AppKit

final class CameraService: NSObject, ObservableObject {
	let session = AVCaptureSession()
	private let sessionQueue = DispatchQueue(label: "camera.session.queue")
	private let photoOutput = AVCapturePhotoOutput()
	private var isConfigured: Bool = false
	private var photoCaptureCompletion: ((NSImage?) -> Void)?

	func start() {
		switch AVCaptureDevice.authorizationStatus(for: .video) {
		case .authorized:
			configureSessionIfNeeded()
			startSession()
		case .notDetermined:
			AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
				DispatchQueue.main.async {
					guard let self = self, granted else { return }
					self.configureSessionIfNeeded()
					self.startSession()
				}
			}
		default:
			break
		}
	}

	func stop() {
		if session.isRunning {
			sessionQueue.async { [weak self] in
				self?.session.stopRunning()
			}
		}
	}

	func capturePhoto(completion: @escaping (NSImage?) -> Void) {
		photoCaptureCompletion = completion
		let settings: AVCapturePhotoSettings
		if photoOutput.availablePhotoCodecTypes.contains(.jpeg) {
			settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
		} else {
			settings = AVCapturePhotoSettings()
		}
		if #available(macOS 13.0, *) {
			settings.maxPhotoDimensions = photoOutput.maxPhotoDimensions
		} else {
			settings.isHighResolutionPhotoEnabled = true
		}
		photoOutput.capturePhoto(with: settings, delegate: self)
	}

	private func configureSessionIfNeeded() {
		guard !isConfigured else { return }
		isConfigured = true

		sessionQueue.async { [weak self] in
			guard let self = self else { return }
			self.session.beginConfiguration()
			self.session.sessionPreset = .photo

			// Input
			if let device = AVCaptureDevice.default(for: .video) {
				do {
					let input = try AVCaptureDeviceInput(device: device)
					if self.session.canAddInput(input) {
						self.session.addInput(input)
					}
				} catch {
					print("CameraService: Failed to create device input: \(error)")
				}
			} else {
				print("CameraService: No video capture device available.")
			}

			// Output
			if self.session.canAddOutput(self.photoOutput) {
				self.session.addOutput(self.photoOutput)
			}

			self.session.commitConfiguration()
		}
	}

	private func startSession() {
		guard !session.isRunning else { return }
		sessionQueue.async { [weak self] in
			self?.session.startRunning()
		}
	}
}

extension CameraService: AVCapturePhotoCaptureDelegate {
	func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
		var image: NSImage? = nil
		if let data = photo.fileDataRepresentation() {
			image = NSImage(data: data)
		}
		DispatchQueue.main.async { [weak self] in
			self?.photoCaptureCompletion?(image)
			self?.photoCaptureCompletion = nil
		}
	}
} 