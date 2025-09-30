import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:image/image.dart' as img;
import 'dart:io';
import 'dart:typed_data';
import '../providers/app_state_provider.dart';

class SigningScreen extends StatefulWidget {
  const SigningScreen({super.key});

  @override
  State<SigningScreen> createState() => _SigningScreenState();
}

class _SigningScreenState extends State<SigningScreen> {
  final GlobalKey _canvasKey = GlobalKey();
  Uint8List? _documentImage;
  Uint8List? _signatureImage;
  final List<Offset> _signaturePositions = [];
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadDocument();
    _loadSignature();
  }

  Future<void> _loadDocument() async {
    final appState = context.read<AppStateProvider>();
    final documentPath = appState.documentPath;
    
    if (documentPath != null) {
      try {
        final file = File(documentPath);
        final bytes = await file.readAsBytes();
        
        // Convert to image if it's a PDF (simplified - in real app you'd use PDF rendering)
        if (path.extension(documentPath).toLowerCase() == '.pdf') {
          // For demo purposes, create a placeholder image
          _documentImage = _createPlaceholderImage();
        } else {
          _documentImage = bytes;
        }
        
        setState(() {});
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error loading document: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _loadSignature() async {
    final appState = context.read<AppStateProvider>();
    final signatureData = appState.signatureData;
    
    if (signatureData != null) {
      try {
        _signatureImage = Uint8List.fromList(signatureData.codeUnits);
        setState(() {});
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error loading signature: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Uint8List _createPlaceholderImage() {
    // Create a simple placeholder image for PDF documents
    final image = img.Image(width: 600, height: 800);
    img.fill(image, color: img.ColorRgb8(255, 255, 255));
    
    // Add some text to indicate it's a document
    img.drawString(image, 'Document Preview', font: img.arial14, x: 50, y: 100);
    img.drawString(image, 'PDF content would be rendered here', font: img.arial14, x: 50, y: 150);
    
    return Uint8List.fromList(img.encodePng(image));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.read<AppStateProvider>().goBackToSignature(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Text(
                    'Document Signing',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Document Canvas
              Expanded(
                child: Card(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey[100],
                    ),
                    child: _buildDocumentCanvas(),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    context,
                    icon: Icons.undo,
                    label: 'Undo',
                    onTap: _undoLastSignature,
                  ),
                  _buildActionButton(
                    context,
                    icon: Icons.clear,
                    label: 'Clear',
                    onTap: _clearAllSignatures,
                  ),
                  _buildActionButton(
                    context,
                    icon: Icons.download,
                    label: 'Download',
                    onTap: _downloadDocument,
                    isPrimary: true,
                  ),
                  _buildActionButton(
                    context,
                    icon: Icons.share,
                    label: 'Share',
                    onTap: _shareDocument,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentCanvas() {
    if (_documentImage == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return GestureDetector(
      onTap: _addSignatureAtPosition,
      child: CustomPaint(
        size: const Size(600, 800),
        painter: DocumentPainter(
          documentImage: _documentImage!,
          signatureImage: _signatureImage,
          signaturePositions: _signaturePositions,
        ),
      ),
    );
  }

  void _addSignatureAtPosition() {
    if (_signatureImage != null) {
      setState(() {
        _signaturePositions.add(const Offset(150, 600));
      });
    }
  }

  void _undoLastSignature() {
    if (_signaturePositions.isNotEmpty) {
      setState(() {
        _signaturePositions.removeLast();
      });
    }
  }

  void _clearAllSignatures() {
    setState(() {
      _signaturePositions.clear();
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All signatures cleared'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _downloadDocument() async {
    if (_isProcessing) return;
    
    setState(() {
      _isProcessing = true;
    });

    try {
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'signed_document_$timestamp.png';
      final filePath = path.join(directory.path, fileName);
      
      // In a real implementation, you would render the canvas to an image
      // For now, we'll just copy the document image
      if (_documentImage != null) {
        final file = File(filePath);
        await file.writeAsBytes(_documentImage!);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Document saved to: $filePath'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error downloading document: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _shareDocument() async {
    // In a real implementation, you would use the share_plus package
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Share functionality would be implemented here'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return Column(
      children: [
        Container(
          width: isPrimary ? 56 : 48,
          height: isPrimary ? 56 : 48,
          decoration: BoxDecoration(
            color: isPrimary
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.surface,
            shape: BoxShape.circle,
            border: isPrimary
                ? null
                : Border.all(
                    color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                  ),
          ),
          child: IconButton(
            onPressed: onTap,
            icon: Icon(
              icon,
              color: isPrimary
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context).colorScheme.onSurface,
              size: isPrimary ? 28 : 24,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}

class DocumentPainter extends CustomPainter {
  final Uint8List documentImage;
  final Uint8List? signatureImage;
  final List<Offset> signaturePositions;

  DocumentPainter({
    required this.documentImage,
    this.signatureImage,
    required this.signaturePositions,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw document background
    final documentImageProvider = MemoryImage(documentImage);
    
    // Draw document
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Colors.white,
    );

    // Draw signatures at their positions
    if (signatureImage != null) {
      for (final position in signaturePositions) {
        final signatureImageProvider = MemoryImage(signatureImage!);
        // In a real implementation, you would properly render the signature image
        // For now, we'll just draw a placeholder
        canvas.drawCircle(
          position,
          20,
          Paint()..color = Colors.blue,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is! DocumentPainter ||
        oldDelegate.signaturePositions != signaturePositions;
  }
}
