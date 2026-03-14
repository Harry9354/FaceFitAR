//
//  CameraService.swift
//  FaceFitAR
//
//  Created by Hariom Kumar on 12/03/26.
//

import AVFoundation

final class CameraService {

    let session = AVCaptureSession()
    let videoOutput = AVCaptureVideoDataOutput()
    private let photoOutput = AVCapturePhotoOutput()

    private(set) var currentPosition: AVCaptureDevice.Position = .front
    private var currentInput: AVCaptureDeviceInput?

    var isMirrored: Bool { currentPosition == .front }

    func startCamera(position: AVCaptureDevice.Position = .front) {
        configureSession(position: position)
        if !session.isRunning {
            session.startRunning()
        }
    }

    func stopCamera() {
        if session.isRunning {
            session.stopRunning()
        }
    }

    func toggleCamera() {
        let next: AVCaptureDevice.Position = (currentPosition == .front) ? .back : .front
        configureSession(position: next)
    }

    func capturePhoto(delegate: AVCapturePhotoCaptureDelegate) {
        let settings = AVCapturePhotoSettings()
        settings.flashMode = .off
        photoOutput.capturePhoto(with: settings, delegate: delegate)
    }

    private func configureSession(position: AVCaptureDevice.Position) {

        session.beginConfiguration()
        session.sessionPreset = .photo

        // Remove existing input
        if let currentInput {
            session.removeInput(currentInput)
            self.currentInput = nil
        }

        // Remove outputs (we will re-add)
        for output in session.outputs {
            session.removeOutput(output)
        }

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position) else {
            session.commitConfiguration()
            return
        }

        do {
            let input = try AVCaptureDeviceInput(device: device)
            if session.canAddInput(input) {
                session.addInput(input)
                currentInput = input
                currentPosition = position
            }
        } catch {
            print("Camera input error:", error)
        }

        // Video output (for Vision)
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        if session.canAddOutput(videoOutput) {
            session.addOutput(videoOutput)
        }

        // Photo output (for real capture)
        if session.canAddOutput(photoOutput) {
            session.addOutput(photoOutput)
        }

        // Match mirroring + orientation with preview
        if let connection = videoOutput.connection(with: .video) {
            if connection.isVideoMirroringSupported {
                connection.automaticallyAdjustsVideoMirroring = false
                connection.isVideoMirrored = (position == .front)
            }
            if connection.isVideoOrientationSupported {
                connection.videoOrientation = .portrait
            }
        }

        session.commitConfiguration()
    }
}

