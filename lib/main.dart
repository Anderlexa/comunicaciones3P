import 'package:flutter/material.dart';
import 'face_service.dart';
import 'register_page.dart';
import 'recognize_page.dart';
import 'permission_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Verificar permisos de cámara
  bool hasPermission = await PermissionService.checkCameraPermission();
  if (!hasPermission) {
    hasPermission = await PermissionService.requestCameraPermission();
  }
  
  final faceService = FaceService(threshold: 0.1);
  await faceService.loadModel();
  runApp(MyApp(faceService: faceService, hasCameraPermission: hasPermission));
}

class MyApp extends StatelessWidget {
  final FaceService faceService;
  final bool hasCameraPermission;
  
  MyApp({required this.faceService, required this.hasCameraPermission});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Face PLC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: HomePage(faceService: faceService, hasCameraPermission: hasCameraPermission),
    );
  }
}

class HomePage extends StatefulWidget {
  final FaceService faceService;
  final bool hasCameraPermission;
  
  HomePage({required this.faceService, required this.hasCameraPermission});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _nodeRedIpController = TextEditingController(text: "192.168.100.75:1880");
  final String _fixedNodeRedIp = "192.168.100.75:1880";
  Map<String, List<double>> _registeredFaces = {};

  @override
  void initState() {
    super.initState();
    _loadRegisteredFaces();
}

  void _loadRegisteredFaces() {
    setState(() {
      _registeredFaces = widget.faceService.embeddings;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Face PLC - Reconocimiento Facial"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Advertencia de permisos
            if (!widget.hasCameraPermission)
              Container(
                padding: EdgeInsets.all(16),
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.red.shade800),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "⚠️ Permisos de cámara no otorgados. La aplicación no funcionará correctamente.",
                        style: TextStyle(color: Colors.red.shade800),
                      ),
                    ),
                  ],
                ),
              ),

            // Panel de registro
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Registro de Usuarios",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                            icon: Icon(Icons.person_add),
                            label: Text("Registrar OPERADOR", style: TextStyle(fontSize: 16)),
                            onPressed: widget.hasCameraPermission 
                              ? () async {
                                  await Navigator.push(
                                    context, 
                                    MaterialPageRoute(
                                      builder: (_) => RegisterPage(
                                        faceService: widget.faceService, 
                                        keyName: 'operador'
                                      )
                                    )
                                  );
                                  _loadRegisteredFaces();
                                }
                              : null,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                            ),
                            icon: Icon(Icons.admin_panel_settings),
                            label: Text("Registrar ADMIN", style: TextStyle(fontSize: 16)),
                            onPressed: widget.hasCameraPermission 
                              ? () async {
                                  await Navigator.push(
                                    context, 
                                    MaterialPageRoute(
                                      builder: (_) => RegisterPage(
                                        faceService: widget.faceService, 
                                        keyName: 'administrador'
                                      )
                                    )
                                  );
                                  _loadRegisteredFaces();
                                }
                              : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // Panel de usuarios registrados
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Usuarios Registrados",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    if (_registeredFaces.isEmpty)
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info, color: Colors.grey.shade600),
                            SizedBox(width: 8),
                            Text(
                              "No hay usuarios registrados",
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      )
                    else
                      ...(_registeredFaces.keys.map((name) => Container(
                        margin: EdgeInsets.only(bottom: 8),
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: name == 'operador' ? Colors.green.shade50 : Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: name == 'operador' ? Colors.green.shade200 : Colors.orange.shade200,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              name == 'operador' ? Icons.person : Icons.admin_panel_settings,
                              color: name == 'operador' ? Colors.green : Colors.orange,
                            ),
                            SizedBox(width: 8),
                            Text(
                              name.toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: name == 'operador' ? Colors.green.shade800 : Colors.orange.shade800,
                              ),
                            ),
                            Spacer(),
                            Icon(Icons.check_circle, color: Colors.green),
                          ],
                        ),
                      )).toList()),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // Botón para limpiar datos
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Gestión de Datos",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: Icon(Icons.delete_forever),
                      label: Text("Limpiar Todos los Datos", style: TextStyle(fontSize: 16)),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text('Confirmar Eliminación'),
                            content: Text('¿Está seguro de que desea eliminar todos los usuarios registrados? Esta acción no se puede deshacer.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text('Cancelar'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: Text('Eliminar', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );
                        
                        if (confirmed == true) {
                          await widget.faceService.clearAllEmbeddings();
                          _loadRegisteredFaces();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Todos los datos han sido eliminados'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // Botón de debug
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Información de Debug",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: Icon(Icons.bug_report),
                      label: Text("Mostrar Info de Debug", style: TextStyle(fontSize: 16)),
                      onPressed: () {
                        final debugInfo = widget.faceService.getDebugInfo();
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text('Información de Debug'),
                            content: SingleChildScrollView(
                              child: Text(debugInfo),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text('Cerrar'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // Panel de configuración Node-RED
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Configuración Node-RED",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: _nodeRedIpController,
                      enabled: false, // Campo deshabilitado
                      decoration: InputDecoration(
                        labelText: "IP Node-RED (fija)",
                        hintText: "IP configurada automáticamente",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.computer),
                        helperText: "Dirección IP fija del servidor Node-RED",
                        filled: true,
                        fillColor: Colors.grey.shade100,
                      ),
                    ),
                    SizedBox(height: 12),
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
                            "💡 Configuración recomendada:",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          SizedBox(height: 4),
                          Text("• 192.168.100.75:1880 - Para red local (recomendado)", style: TextStyle(fontSize: 12)),
                          Text("• 127.0.0.1:1880 - Para desarrollo local", style: TextStyle(fontSize: 12)),
                          Text("• Puerto por defecto: 1880", style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // Botón de reconocimiento
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 20),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                elevation: 4,
              ),
              icon: Icon(Icons.face, size: 24),
              label: Text("Iniciar Reconocimiento", style: TextStyle(fontSize: 18)),
              onPressed: widget.hasCameraPermission 
                ? () => Navigator.push(
                    context, 
                    MaterialPageRoute(
                      builder: (_) => RecognizePage(
                        faceService: widget.faceService, 
                        nodeRedIp: _fixedNodeRedIp
                      )
                    )
                  )
                : null,
            ),

            SizedBox(height: 24),

            // Panel de códigos de retorno
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
        child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
            Text(
                      "Códigos de Retorno para PLC",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildCodeCard(0, "No reconocido", Colors.red, Icons.person_off),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: _buildCodeCard(1, "Operador", Colors.green, Icons.person),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: _buildCodeCard(2, "Administrador", Colors.orange, Icons.admin_panel_settings),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCodeCard(int code, String label, Color color, IconData icon) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          SizedBox(height: 8),
          Text(
            "$code",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
