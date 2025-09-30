# Sign From Snap - Flutter

A Flutter document signing application that allows users to upload documents, create signatures, and sign documents.

## Features

- **Document Upload**: Upload PDF, DOC, DOCX, or image files
- **Signature Creation**: Create signatures by drawing, taking photos, or uploading images
- **Document Signing**: Place signatures on documents and save the signed document
- **Modern UI**: Clean, modern interface with Material Design 3

## Getting Started

### Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd sign-from-snap-flutter
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the application:
```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── providers/
│   └── app_state_provider.dart  # State management
├── screens/
│   ├── upload_screen.dart       # Document upload screen
│   ├── signature_screen.dart    # Signature creation screen
│   └── signing_screen.dart      # Document signing screen
└── widgets/
    └── signature_pad.dart       # Custom signature pad widget
```

## Dependencies

- **provider**: State management
- **file_picker**: File selection
- **image_picker**: Camera and gallery access
- **flutter_signature_pad**: Signature drawing
- **path_provider**: File system access
- **image**: Image processing

## Usage

1. **Upload Document**: Select a PDF or image file from your device
2. **Create Signature**: Choose to draw, take a photo, or upload an image for your signature
3. **Sign Document**: Place your signature on the document and save the result

## Platform Support

- Android
- iOS
- Web (with limitations for file access)

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

This project is licensed under the MIT License.
