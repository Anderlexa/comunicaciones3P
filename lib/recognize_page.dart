import 'dart:io';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:http/http.dart' as http;
import 'face_service.dart';
import 'operator_page.dart';
import 'admin_page.dart';

class RecognizePage extends StatefulWidget {
  final FaceService faceService;
  final String nodeRedIp;

  RecognizePage({required this.faceService, required this.nodeRedIp});

  @override
  _RecognizePageState createState() => _RecognizePageState();
}

class _RecognizePageState extends State<RecognizePage> {
  CameraController? _cameraController;
  bool _isInitialized = false;
  bool _isRecognizing = false;
  bool _isRecognized = false; // Nueva variable para controlar si ya se reconoció
  String _status = 'Inicializando cámara...';
  String _lastRecognized = '';
  int _lastCode = -1;
  Timer? _recognitionTimer;
  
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
        _status = 'Cámara lista. Iniciando reconocimiento...';
      });
      _startRecognition();
    } catch (e) {
      setState(() {
        _status = 'Error al inicializar la cámara: $e';
      });
    }
  }

  void _startRecognition() {
    _recognitionTimer = Timer.periodic(Duration(milliseconds: 1000), (timer) {
      if (!_isRecognizing && !_isRecognized) { // Solo reconocer si no se ha reconocido aún
        _performRecognition();
      }
    });
  }

  Future<void> _performRecognition() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized || _isRecognized) {
      return;
    }

    setState(() {
      _isRecognizing = true;
    });

    try {
      final image = await _cameraController!.takePicture();
      final file = File(image.path);
      final bytes = await file.readAsBytes();
      final imageData = img.decodeImage(bytes);

      if (imageData == null) {
        throw Exception('No se pudo procesar la imagen');
      }

      // Detectar rostro
      final inputImage = InputImage.fromFilePath(image.path);
      final faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        setState(() {
          _status = 'No se detectó ningún rostro';
          _lastRecognized = '';
          _lastCode = 0;
        });
        return;
      }

      if (faces.length > 1) {
        setState(() {
          _status = 'Se detectaron múltiples rostros';
          _lastRecognized = '';
          _lastCode = 0;
        });
        return;
      }

      // Reconocer rostro
      print('RecognizePage: Iniciando reconocimiento facial...');
      final recognizedName = await widget.faceService.recognizeFace(imageData);
      
      if (recognizedName == null) {
        print('RecognizePage: Rostro no reconocido');
        setState(() {
          _status = 'Rostro no reconocido';
          _lastRecognized = '';
          _lastCode = 0;
        });
        return;
      }
      
      print('RecognizePage: Rostro reconocido como: $recognizedName');

      // Determinar código según el tipo de usuario
      int code;
      String status;
      
      if (recognizedName == 'operador') {
        code = 1;
        status = 'Operador reconocido';
      } else if (recognizedName == 'administrador') {
        code = 2;
        status = 'Administrador reconocido';
      } else {
        code = 0;
        status = 'Usuario no autorizado';
      }

      // Detener el reconocimiento automáticamente
      _recognitionTimer?.cancel();
      
      setState(() {
        _status = status;
        _lastRecognized = recognizedName;
        _lastCode = code;
        _isRecognized = true; // Marcar como reconocido
      });

      // Enviar a Node-RED
      await _sendToNodeRed(code);

      // Navegar a la página específica según el usuario reconocido
      if (recognizedName == 'operador') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => OperatorPage(nodeRedIp: widget.nodeRedIp),
          ),
        );
      } else if (recognizedName == 'administrador') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AdminPage(nodeRedIp: widget.nodeRedIp),
          ),
        );
      }

    } catch (e) {
      setState(() {
        _status = 'Error: $e';
      });
    } finally {
      setState(() {
        _isRecognizing = false;
      });
    }
  }

  Future<void> _sendToNodeRed(int code) async {
    try {
      final url = 'http://${widget.nodeRedIp}/plc';
      print('Reconocimiento: Intentando enviar código $code a: $url');
      
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'User-Agent': 'Flutter-App/1.0',
        },
        body: 'valor=$code',
      ).timeout(Duration(seconds: 10));

      print('Reconocimiento: Respuesta recibida - Status: ${response.statusCode}');
      print('Reconocimiento: Cuerpo de respuesta: ${response.body}');

      if (response.statusCode == 200) {
        print('Reconocimiento: Código $code enviado exitosamente a Node-RED');
      } else {
        print('Reconocimiento: Error al enviar a Node-RED: ${response.statusCode}');
        print('Reconocimiento: Respuesta de error: ${response.body}');
      }
    } catch (e) {
      print('Reconocimiento: Error de conexión con Node-RED: $e');
      print('Reconocimiento: Tipo de error: ${e.runtimeType}');
    }
  }

  Future<void> _logout() async {
    // Enviar código 0 (no reconocido) a Node-RED
    await _sendToNodeRed(0);
    
    // Regresar a la página principal
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _recognitionTimer?.cancel();
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reconocimiento Facial'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.stop),
            onPressed: () {
              _recognitionTimer?.cancel();
              Navigator.pop(context);
            },
          ),
        ],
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
                        // Overlay para mostrar el estado
                        Positioned(
                          top: 20,
                          left: 20,
                          right: 20,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  _status,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                if (_lastRecognized.isNotEmpty)
                                  Text(
                                    'Usuario: $_lastRecognized',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        // Indicador de procesamiento
                        if (_isRecognizing && !_isRecognized)
                          Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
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
                                Text(
                                  'Procesando...',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        // Mensaje de reconocimiento exitoso
                        if (_isRecognized)
                          Container(
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.white,
                                  size: 48,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  '¡Usuario Reconocido!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  _lastRecognized.toUpperCase(),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Código: $_lastCode',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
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
                // Panel de códigos
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Códigos de Reconocimiento',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildCodeIndicator(0, 'No reconocido', Colors.red),
                          _buildCodeIndicator(1, 'Operador', Colors.green),
                          _buildCodeIndicator(2, 'Administrador', Colors.orange),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                // Botón de cerrar sesión (solo visible cuando se ha reconocido)
                if (_isRecognized)
                  ElevatedButton.icon(
                    onPressed: _logout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                    icon: Icon(Icons.logout),
                    label: Text('Cerrar Sesión'),
                  ),
                SizedBox(height: 16),
                // Información de conexión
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
                        'Configuración Node-RED:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text('IP: ${widget.nodeRedIp}'),
                      Text('Puerto: 1880'),
                      Text('Endpoint: /plc'),
                      Text('Método: POST'),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                // Botón para detener
                ElevatedButton(
                  onPressed: () {
                    _recognitionTimer?.cancel();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  ),
                  child: Text('Detener Reconocimiento'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeIndicator(int code, String label, Color color) {
    final isActive = _lastCode == code;
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isActive ? color : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive ? color : Colors.grey.shade400,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            '$code',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isActive ? Colors.white : Colors.black,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isActive ? Colors.white : Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
