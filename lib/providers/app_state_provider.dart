import 'package:flutter/material.dart';

enum AppStep { upload, signature, signing }

class AppStateProvider extends ChangeNotifier {
  AppStep _currentStep = AppStep.upload;
  String? _documentPath;
  String? _signatureData;

  AppStep get currentStep => _currentStep;
  String? get documentPath => _documentPath;
  String? get signatureData => _signatureData;

  void setDocumentPath(String path) {
    _documentPath = path;
    _currentStep = AppStep.signature;
    notifyListeners();
  }

  void setSignatureData(String signature) {
    _signatureData = signature;
    _currentStep = AppStep.signing;
    notifyListeners();
  }

  void goBackToUpload() {
    _currentStep = AppStep.upload;
    _documentPath = null;
    _signatureData = null;
    notifyListeners();
  }

  void goBackToSignature() {
    _currentStep = AppStep.signature;
    _signatureData = null;
    notifyListeners();
  }
}
