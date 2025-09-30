import 'package:flutter_test/flutter_test.dart';
import 'package:sign_from_snap_flutter/main.dart';
import 'package:sign_from_snap_flutter/providers/app_state_provider.dart';

void main() {
  testWidgets('App starts with upload screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the upload screen is displayed
    expect(find.text('Upload Document'), findsOneWidget);
    expect(find.text('Upload a document'), findsOneWidget);
  });

  testWidgets('State provider navigation works', (WidgetTester tester) async {
    final provider = AppStateProvider();
    
    // Test initial state
    expect(provider.currentStep, AppStep.upload);
    
    // Test navigation to signature
    provider.setDocumentPath('/test/path');
    expect(provider.currentStep, AppStep.signature);
    expect(provider.documentPath, '/test/path');
    
    // Test navigation to signing
    provider.setSignatureData('test_signature');
    expect(provider.currentStep, AppStep.signing);
    expect(provider.signatureData, 'test_signature');
    
    // Test back navigation
    provider.goBackToSignature();
    expect(provider.currentStep, AppStep.signature);
    expect(provider.signatureData, null);
    
    provider.goBackToUpload();
    expect(provider.currentStep, AppStep.upload);
    expect(provider.documentPath, null);
  });
}
