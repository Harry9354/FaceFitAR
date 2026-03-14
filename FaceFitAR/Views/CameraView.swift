//
//  CameraView.swift
//  FaceFitAR
//
//  Created by Hariom Kumar on 12/03/26.
//

import SwiftUI
import UIKit
import Vision

struct CameraView: View {

    @StateObject var vm = CameraViewModel()
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showLastPhoto = false

    var body: some View {

        ZStack {

            GeometryReader { geo in
                ZStack {
                    CameraPreview(session: vm.cameraService.session,
                                  isMirrored: vm.cameraService.isMirrored,
                                  onPreviewLayer: { _ in })
                        .ignoresSafeArea()

                    if let filterName = vm.selectedFilter,
                       let face = vm.faceObservation,
                       let placement = vm.overlayPlacement(face: face,
                                                          in: geo.size,
                                                          filterName: filterName,
                                                          isMirrored: false,
                                                          usePreviewLayerMapping: false) {
                        Image(filterName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: placement.size.width, height: placement.size.height)
                            .rotationEffect(.zero)
                            .position(x: placement.center.x, y: placement.center.y)
                            .animation(.easeOut(duration: 0.08), value: vm.faceRect)
                            .animation(nil, value: vm.selectedFilter)
                    }
                }
            }

            VStack {
                HStack {
                    Button(action: {
                        vm.toggleCamera()
                    }) {
                        Image(systemName: "camera.rotate")
                            .font(.system(size: 20, weight: .semibold))
                            .padding(10)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    .padding([.top, .leading], 16)

                    Spacer()
                    Button(action: {
                        authVM.logout()
                    }) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.system(size: 20, weight: .semibold))
                            .padding(10)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    .padding([.top, .trailing], 16)
                }

                Spacer()

                VStack(spacing: 16) {

                    HStack(alignment: .center) {
                        Button(action: { showLastPhoto = true }) {
                            Group {
                                if let img = vm.lastCapturedImage {
                                    Image(uiImage: img)
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(.white.opacity(0.15))
                                        .overlay(
                                            Image(systemName: "photo")
                                                .foregroundColor(.white.opacity(0.8))
                                        )
                                }
                            }
                            .frame(width: 54, height: 54)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(.white.opacity(0.25), lineWidth: 1)
                            )
                        }
                        .disabled(vm.lastCapturedImage == nil)

                        Spacer()

                        Button(action: { vm.capturePhotoWithFilter() }) {
                            ZStack {
                                Circle()
                                    .fill(.white.opacity(0.2))
                                    .frame(width: 74, height: 74)

                                Circle()
                                    .fill(.white)
                                    .frame(width: 64, height: 64)
                            }
                        }

                        Spacer()

                        Color.clear
                            .frame(width: 54, height: 54)
                    }
                    .padding(.horizontal, 24)

                    FilterSelectorView(selected: $vm.selectedFilter)
                }
                .padding(.bottom, 24)
            }
        }
        .onAppear {
            vm.startCamera()
        }
        .sheet(isPresented: $showLastPhoto) {
            ZStack {
                Color.black.ignoresSafeArea()
                if let img = vm.lastCapturedImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFit()
                        .ignoresSafeArea()
                } else {
                    Text("No recent photo")
                        .foregroundColor(.white)
                }
            }
        }
    }
}

#Preview {
    CameraView()
        .environmentObject(AuthViewModel())
}

