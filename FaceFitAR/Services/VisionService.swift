//
//  VisionService.swift
//  FaceFitAR
//
//  Created by Hariom Kumar on 12/03/26.
//

import Vision

class VisionService {

    func detectFace(image: CGImage,
                    orientation: CGImagePropertyOrientation = .up,
                    completion: @escaping ([VNFaceObservation]) -> Void) {

        let request = VNDetectFaceLandmarksRequest { request, error in

            if let faces = request.results as? [VNFaceObservation] {
                completion(faces)
            }

        }

        let handler = VNImageRequestHandler(cgImage: image, orientation: orientation)

        try? handler.perform([request])
    }
}
