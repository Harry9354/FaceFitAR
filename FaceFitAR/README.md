# FaceFit AR (iOS)

FaceFit AR is an iOS face-filter camera app built with **SwiftUI**, **AVFoundation**, **Vision**, and **Firebase**.  
It detects a user’s face in real time and applies fun filters like a rose crown, dog ears + nose, and sunglasses.

# 1. Introduction

FaceFit AR is a high-performance native iOS application designed to deliver real-time face filters using AI-powered facial detection and landmark tracking. The app leverages Apple’s advanced frameworks to ensure smooth rendering, accurate alignment, and seamless user experience.

This project focuses on combining computer vision, augmented reality, and native iOS development principles while maintaining strong architectural standards and performance optimization.

# 2. Objectives

The primary objectives of this project are:

To build a real-time face filter application using native iOS technologies
To implement accurate facial landmark detection and tracking
To ensure smooth and responsive UI/UX
To follow MVVM architecture for scalability and maintainability
To optimize performance for real-time rendering

# 3. Application Overview
Attribute	  Description
App Name	   FaceFit AR
Platform	  iOS (Native)
Category	  Camera / AI / Entertainment
Language	  Swift

# 4. Problem Statement

Many face filter applications suffer from:
Poor face alignment
Lag in real-time rendering
Inconsistent tracking during head movement

FaceFit AR addresses these issues by using Apple’s optimized frameworks to deliver:
Precise facial landmark detection
Real-time dynamic filter adjustment
Smooth and responsive performance

# 5. Features

# 5.1 Authentication System
Email & Password-based login/signup
Input validation
Secure session management using Firebase Authentication

# 5.2 Real-Time Face Detection
Detect faces using Vision Framework
Extract facial landmarks (eyes, nose, mouth, contours)
Handle dynamic head movements (rotation, tilt, scaling)

# 5.3 Face Filter Application
Overlay filters such as:
Rose crown
Animal ears
Glasses
Masks

Automatic:
Position alignment
Scaling
Rotation adjustment
Smooth switching between filters

# 5.4 Media Capture
Capture filtered photos
Save images to Photos Library
(Optional) Record short videos with filters

# 5.5 Database Integration
Store user profile data
Save filter usage metadata
Use CoreData or Firebase Firestore

# 6. Technology Stack
Core Technologies
Swift – Programming language
AVFoundation – Camera handling
Vision Framework – Face detection & landmarks
CoreAnimation / ARKit – Filter rendering
Backend & Storage
Firebase Authentication – User authentication
Firebase Firestore / CoreData – Data persistence
Development Practices
MVVM Architecture
Git Version Control

# 7. System Architecture

The app follows the MVVM (Model-View-ViewModel) architecture:

# Model
Represents data (User, Filter, Metadata)

# View
SwiftUI/UIKit views
Camera preview UI
Filter selector UI

# ViewModel
Handles:
Business logic
Face detection data processing
Filter positioning calculations
API/database interactions

# 8. Core Modules

# 8.1 Camera Module
Built using AVFoundation
Provides real-time camera feed
Optimized for fast initialization

# 8.2 Face Detection Module
Uses Vision Framework
Detects:
Face bounding box
Facial landmarks

# 8.3 Filter Rendering Module
Uses CoreAnimation / ARKit
Applies overlays on detected landmarks
Ensures smooth frame updates

# 8.4 Authentication Module
Firebase-based login/signup
Session handling

# 8.5 Data Management Module
Stores user data and usage analytics
Supports offline (CoreData) or cloud (Firestore)

# 9. Performance Optimization

To ensure high performance:
Use hardware-accelerated rendering (Metal via ARKit/CoreAnimation)
Optimize frame processing for low latency
Efficient memory management (avoid retain cycles, reuse buffers)
Reduce unnecessary UI updates
Perform background processing for non-UI tasks
Ensure fast camera startup time

# 10. UI/UX Design
Key Design Principles
Minimal and modern interface
Smooth transitions and animations
Intuitive user interaction
UI Components
Full-screen camera preview
Bottom filter selection carousel
Capture button
Authentication screens
Responsiveness
Adaptive layout for all iPhone screen sizes
Safe area handling

# 11. Security Considerations
Secure authentication via Firebase
Input validation for user data
Proper permission handling (Camera, Photos)
Safe storage of sensitive data

# 12. Future Enhancements
Video recording with filters
Custom filter creation
Social sharing integration
AI-based personalized filters
Multi-face detection support
13. Conclusion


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






