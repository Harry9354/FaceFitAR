# FaceFit AR (iOS)

FaceFit AR is an iOS face-filter camera app built with **SwiftUI**, **AVFoundation**, **Vision**, and **Firebase**.  
It detects a user’s face in real time and applies fun filters like a rose crown, dog ears + nose, and sunglasses.

## Features

- **Authentication**
  - Email/password signup & login via Firebase Authentication
  - Basic validation and error messages
  - Session persistence (auto-login if user already authenticated)

- **Real-time Camera + Tracking**
  - Front/back camera toggle using `AVCaptureSession`
  - Live face detection with Apple’s Vision framework
  - Landmark-based filter placement (eyes, nose, face box)
  - Smooth overlay movement as the user moves/tilts

- **Face Filters**
  - Rose crown
  - Dog ears + nose
  - Sunglasses
  - Bottom filter selector bar for quick switching
  - “No filter” option

- **Capture**
  - Tap to capture filtered photo
  - Saves composited image to Photos Library
  - Recent thumbnail preview in camera screen

- **Architecture & Tech**
  - MVVM with service layer:
    - AuthViewModel, CameraViewModel
    - FirebaseService, CameraService, VisionService
  - SwiftUI views for auth and camera screens
  - Firebase (Auth + Firestore) for auth + simple analytics

## Project Structure

- **App**
  - `FaceFitARApp.swift` – entry point, decides between login and camera
  - `Constants.swift` – global constants (e.g. app name)

- **ViewModels**
  - `AuthViewModel.swift` – login/register, validation, session
  - `CameraViewModel.swift` – camera pipeline, Vision detection, filter placement

- **Views**
  - `LoginView.swift` – login UI with light blue background and icon
  - `RegisterView.swift` – signup UI with same style
  - `CameraView.swift` – full-screen camera, overlays, controls
  - `FilterSelectorView.swift` – bottom filter picker
  - `CameraPreview.swift` – `AVCaptureVideoPreviewLayer` wrapped in SwiftUI
  - `StatefulPreviewWrapper.swift` – helper for SwiftUI previews

- **Services**
  - `FirebaseService.swift` – Firestore writes for filter usage
  - `CameraService.swift` – camera session configuration
  - `VisionService.swift` – face/landmarks detection

## Requirements

- Xcode 15 or later
- iOS 17+ (simulator or device, **device recommended** for camera)
- Swift 5.9+
- A Firebase project with:
  - iOS app configured and `GoogleService-Info.plist` added to the target
  - Email/Password sign-in method enabled
  - Firestore enabled

## Setup

1. **Clone the repo**

   ```bash
   git clone https://github.com/<your-username>/FaceFitAR.git
   cd FaceFitAR



## USER-FLOW DIAGRAM


Start
  │
  ▼
Launch App
  │
  ▼
Check User Authentication
  │
  ├──► User Not Registered
  │         │
  │         ▼
  │     Sign Up Screen
  │         │
  │         ▼
  │       Login
  │
  └──► User Already Registered
            │
            ▼
        Login Screen
            │
            ▼
       Open Camera Screen
            │
            ▼
       Select Face Filter
      (Sunglasses / Dog Ears / Rose Crown)
            │
            ▼
        Capture Photo
            │
            ▼
        Save Photo
     (Photos Library / Firestore)
            │
            ▼
            End
