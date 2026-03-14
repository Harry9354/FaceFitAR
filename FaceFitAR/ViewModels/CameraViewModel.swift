//
//  CameraViewModel.swift
//  FaceFitAR
//
//  Created by Hariom Kumar on 12/03/26.
//

import SwiftUI
import AVFoundation
import Combine
import Vision
import CoreImage
import Photos

class CameraViewModel: NSObject,
ObservableObject,
AVCaptureVideoDataOutputSampleBufferDelegate {

    let cameraService = CameraService()
    let visionService = VisionService()
    private let firebaseService = FirebaseService()

    @Published var faceRect: CGRect = .zero
    @Published var faceObservation: VNFaceObservation?

    @Published var selectedFilter: String? = nil {
        didSet {
            guard selectedFilter != oldValue else { return }
            if let selectedFilter {
                firebaseService.saveFilterUsage(filter: selectedFilter)
            }
        }
    }

    @Published var lastCapturedImage: UIImage?

    private var isProcessingFrame = false
    private weak var previewLayer: AVCaptureVideoPreviewLayer?

    func startCamera() {

        cameraService.videoOutput.setSampleBufferDelegate(
            self,
            queue: DispatchQueue(label: "videoQueue")
        )

        cameraService.startCamera(position: .front)
    }

    func setPreviewLayer(_ layer: AVCaptureVideoPreviewLayer) {
        previewLayer = layer
    }

    func toggleCamera() {
        cameraService.toggleCamera()
    }

    func capturePhotoWithFilter() {
        let delegate = PhotoCaptureDelegate { [weak self] image in
            guard let self else { return }
            self.processAndSaveCaptured(image: image)
        }
        // Keep delegate alive until callback
        photoCaptureDelegate = delegate
        cameraService.capturePhoto(delegate: delegate)
    }

    private var photoCaptureDelegate: PhotoCaptureDelegate?

    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {

        // Avoid queuing multiple Vision requests at once
        if isProcessingFrame { return }
        isProcessingFrame = true

        guard let pixelBuffer =
        CMSampleBufferGetImageBuffer(sampleBuffer) else {
            isProcessingFrame = false
            return
        }

        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)

        let context = CIContext()

        guard let cgImage =
        context.createCGImage(ciImage, from: ciImage.extent) else {
            isProcessingFrame = false
            return
        }

        let orientation: CGImagePropertyOrientation = cameraService.currentPosition == .front ? .rightMirrored : .right

        visionService.detectFace(image: cgImage, orientation: orientation) { [weak self] faces in

            guard let self = self else { return }

            self.isProcessingFrame = false

            DispatchQueue.main.async {

                if let face = faces.first {
                    self.faceRect = face.boundingBox
                    self.faceObservation = face
                } else {
                    self.faceRect = .zero
                    self.faceObservation = nil
                }
            }
        }
    }

    private func processAndSaveCaptured(image: UIImage) {
        guard selectedFilter != nil else {
            let normalized = normalizeCapturedImage(image)
            saveToPhotos(image: normalized)
            DispatchQueue.main.async { self.lastCapturedImage = normalized }
            return
        }

        let normalized = normalizeCapturedImage(image)

        guard let cgImage = normalized.cgImage else {
            saveToPhotos(image: normalized)
            DispatchQueue.main.async { self.lastCapturedImage = normalized }
            return
        }

        visionService.detectFace(image: cgImage, orientation: .up) { [weak self] faces in
            guard let self else { return }
            let face = faces.first
            let composited = self.compositeFilter(on: normalized, face: face)

            self.saveToPhotos(image: composited)
            DispatchQueue.main.async {
                self.lastCapturedImage = composited
            }
        }
    }

    private func compositeFilter(on photo: UIImage, face: VNFaceObservation?) -> UIImage {
        guard let face else { return photo }
        guard let filterName = selectedFilter else { return photo }
        guard let overlayImage = UIImage(named: filterName) else { return photo }

        let photoSize = CGSize(width: photo.size.width * photo.scale, height: photo.size.height * photo.scale)

        UIGraphicsBeginImageContextWithOptions(photoSize, true, 1.0)
        defer { UIGraphicsEndImageContext() }

        photo.draw(in: CGRect(origin: .zero, size: photoSize))

        guard let placement = overlayPlacement(face: face,
                                              in: photoSize,
                                              filterName: filterName,
                                              isMirrored: false,
                                              usePreviewLayerMapping: false) else {
            return photo
        }

        guard let ctx = UIGraphicsGetCurrentContext() else { return photo }
        ctx.saveGState()
        ctx.translateBy(x: placement.center.x, y: placement.center.y)
        ctx.rotate(by: placement.rotation)

        let drawRect = CGRect(x: -placement.size.width / 2,
                              y: -placement.size.height / 2,
                              width: placement.size.width,
                              height: placement.size.height)
        overlayImage.draw(in: drawRect, blendMode: .normal, alpha: 1.0)

        ctx.restoreGState()

        return UIGraphicsGetImageFromCurrentImageContext() ?? photo
    }

    private func normalizeCapturedImage(_ image: UIImage) -> UIImage {
        let upright = image.normalizedOrientation()
        if cameraService.currentPosition == .front {
            return upright.flippedHorizontally()
        }
        return upright
    }

    func overlayPlacement(face: VNFaceObservation,
                          in size: CGSize,
                          filterName: String,
                          isMirrored: Bool,
                          usePreviewLayerMapping: Bool = true) -> (center: CGPoint, size: CGSize, rotation: CGFloat)? {
        guard let landmarks = face.landmarks else { return nil }

        let box = face.boundingBox

        func convert(_ p: CGPoint) -> CGPoint {
            let nx = box.origin.x + p.x * box.size.width
            let ny = box.origin.y + p.y * box.size.height

            let capturePoint = CGPoint(x: nx, y: 1 - ny)

            if usePreviewLayerMapping, let previewLayer {
                let layerPoint = previewLayer.layerPointConverted(fromCaptureDevicePoint: capturePoint)
                return layerPoint
            }

            return CGPoint(x: capturePoint.x * size.width, y: capturePoint.y * size.height)
        }

        func average(_ region: VNFaceLandmarkRegion2D?) -> CGPoint? {
            guard let region else { return nil }
            let points = region.normalizedPoints
            guard !points.isEmpty else { return nil }
            let sum = points.reduce(CGPoint.zero) { partial, p in
                CGPoint(x: partial.x + CGFloat(p.x), y: partial.y + CGFloat(p.y))
            }
            return CGPoint(x: sum.x / CGFloat(points.count), y: sum.y / CGFloat(points.count))
        }

        guard let leftEye = average(landmarks.leftEye),
              let rightEye = average(landmarks.rightEye) else {
            return nil
        }

        let left = convert(leftEye)
        let right = convert(rightEye)
        let eyeCenter = CGPoint(x: (left.x + right.x) / 2, y: (left.y + right.y) / 2)
        let eyeDistance = hypot(right.x - left.x, right.y - left.y)

        let roll = CGFloat(truncating: face.roll ?? 0)
        let rotation = isMirrored ? roll : -roll

        if filterName == "sunglass" {
            let w = eyeDistance * 3.4
            let h = w * 0.55
            let center = CGPoint(x: eyeCenter.x, y: eyeCenter.y)
            return (center, CGSize(width: w, height: h), rotation)
        } else if filterName == "dog_ears" {
            if let nosePoint = average(landmarks.nose) {
                let nose = convert(nosePoint)
                let center = CGPoint(x: nose.x, y: nose.y - eyeDistance * 0.15)
                let w = eyeDistance * 3.2
                let h = w * 1.1
                return (center, CGSize(width: w, height: h), rotation)
            } else {
                let faceTop = convert(CGPoint(x: 0.5, y: 1.0))
                let faceBottom = convert(CGPoint(x: 0.5, y: 0.0))
                let faceHeightPx = abs(faceBottom.y - faceTop.y)
                let center = CGPoint(x: eyeCenter.x, y: faceTop.y - faceHeightPx * 0.10)
                let w = eyeDistance * 3.0
                let h = w * 0.9
                return (center, CGSize(width: w, height: h), rotation)
            }
        } else {
            let faceTop = convert(CGPoint(x: 0.5, y: 1.0))
            let faceBottom = convert(CGPoint(x: 0.5, y: 0.0))
            let faceHeightPx = abs(faceBottom.y - faceTop.y)
            let center = CGPoint(x: eyeCenter.x, y: faceTop.y - faceHeightPx * 0.15)
            let w = eyeDistance * 3.8
            let h = w * 0.8
            return (center, CGSize(width: w, height: h), rotation)
        }
    }

    private func saveToPhotos(image: UIImage) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else { return }
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }
        }
    }
}

final class PhotoCaptureDelegate: NSObject, AVCapturePhotoCaptureDelegate {
    private let onPhoto: (UIImage) -> Void

    init(onPhoto: @escaping (UIImage) -> Void) {
        self.onPhoto = onPhoto
    }

    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto,
                     error: Error?) {
        if let error {
            print("Photo capture error:", error)
            return
        }
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else { return }
        onPhoto(image)
    }
}

private extension UIImage {
    func normalizedOrientation() -> UIImage {
        if imageOrientation == .up { return self }
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        defer { UIGraphicsEndImageContext() }
        draw(in: CGRect(origin: .zero, size: size))
        return UIGraphicsGetImageFromCurrentImageContext() ?? self
    }

    func flippedHorizontally() -> UIImage {
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        defer { UIGraphicsEndImageContext() }
        guard let ctx = UIGraphicsGetCurrentContext() else { return self }
        ctx.translateBy(x: size.width, y: 0)
        ctx.scaleBy(x: -1, y: 1)
        draw(in: CGRect(origin: .zero, size: size))
        return UIGraphicsGetImageFromCurrentImageContext() ?? self
    }
}
