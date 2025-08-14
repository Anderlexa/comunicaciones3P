import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'face_service.dart';

class RegisterPage extends StatefulWidget {
  final FaceService faceService;
  final String keyName;

  RegisterPage({required this.faceService, required this.keyName});

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  CameraController? _cameraController;
  bool _isInitialized = false;
  bool _isProcessing = false;
  String _status = 'Inicializando cámara...';
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.accurate,
      enableLandmarks: true,
      enableClassification: true,
      enableTracking: true,
      minFaceSize: 0.15,
    ),
  );

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      setState(() {
        _status = 'No se encontraron cámaras disponibles';
      });
      return;
    }

    // Buscar la cámara frontal
    CameraDescription? frontCamera;
    for (final camera in cameras) {
      if (camera.lensDirection == CameraLensDirection.front) {
        frontCamera = camera;
        break;
      }
    }

    // Si no hay cámara frontal, usar la primera disponible
    final selectedCamera = frontCamera ?? cameras[0];

    _cameraController = CameraController(
      selectedCamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await _cameraController!.initialize();
      setState(() {
        _isInitialized = true;
        _status = 'Cámara lista. Posicione su rostro en el centro.';
      });
    } catch (e) {
      setState(() {
        _status = 'Error al inicializar la cámara: $e';
      });
    }
  }

  Future<void> _captureAndRegister() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    setState(() {
      _isProcessing = true;
      _status = 'Capturando imagen...';
    });

    try {
      final image = await _cameraController!.takePicture();
      final file = File(image.path);
      final bytes = await file.readAsBytes();
      final imageData = img.decodeImage(bytes);

      if (imageData == null) {
        throw Exception('No se pudo procesar la imagen');
      }

      setState(() {
        _status = 'Detectando rostro...';
      });

      // Detectar rostro
      final inputImage = InputImage.fromFilePath(image.path);
      final faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        setState(() {
          _status = 'No se detectó ningún rostro. Intente de nuevo.';
          _isProcessing = false;
        });
        return;
      }

      if (faces.length > 1) {
        setState(() {
          _status = 'Se detectaron múltiples rostros. Solo debe haber uno.';
          _isProcessing = false;
        });
        return;
      }

      setState(() {
        _status = 'Registrando rostro...';
      });

      // Registrar el rostro
      await widget.faceService.registerFace(widget.keyName, imageData);

      setState(() {
        _status = '${widget.keyName.toUpperCase()} registrado exitosamente!';
        _isProcessing = false;
      });

      // Mostrar mensaje de éxito
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.keyName.toUpperCase()} registrado correctamente'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      // Regresar a la página anterior después de un breve delay
      Future.delayed(Duration(seconds: 2), () {
        Navigator.pop(context);
      });

    } catch (e) {
      setState(() {
        _status = 'Error: $e';
        _isProcessing = false;
      });
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registrar ${widget.keyName.toUpperCase()}'),
        backgroundColor: widget.keyName == 'operador' ? Colors.green : Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              child: _isInitialized
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        CameraPreview(_cameraController!),
                        // Overlay para guiar al usuario
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          width: 200,
                          height: 200,
                        ),
                        Positioned(
                          top: 50,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Posicione su rostro en el círculo',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Center(
                      child: CircularProgressIndicator(),
                    ),
            ),
          ),
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  _status,
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _isInitialized && !_isProcessing ? _captureAndRegister : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.keyName == 'operador' ? Colors.green : Colors.orange,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  ),
                  child: _isProcessing
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            SizedBox(width: 8),
                            Text('Procesando...'),
                          ],
                        )
                      : Text('Capturar y Registrar'),
                ),
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Instrucciones:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text('• Asegúrese de tener buena iluminación'),
                      Text('• Mire directamente a la cámara'),
                      Text('• Mantenga una expresión neutra'),
                      Text('• No debe haber otras personas en el encuadre'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
