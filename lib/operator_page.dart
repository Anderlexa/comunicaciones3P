import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class OperatorPage extends StatefulWidget {
  final String nodeRedIp;

  OperatorPage({required this.nodeRedIp});

  @override
  _OperatorPageState createState() => _OperatorPageState();
}

class _OperatorPageState extends State<OperatorPage> {
  Timer? _sendTimer;
  bool _isSending = true;
  
  // Estado para los botones de marcha/paro del operador
  bool _marchaActiva = false;
  bool _paroActivo = true;

  @override
  void initState() {
    super.initState();
    _startSending();
  }

  void _startSending() {
    // Enviar inmediatamente al abrir la página
    _sendToNodeRed(1);
    
    // Configurar timer para enviar cada 2 segundos
    _sendTimer = Timer.periodic(Duration(seconds: 2), (timer) {
      if (_isSending) {
        _sendToNodeRed(1);
      }
    });
  }

  Future<void> _sendToNodeRed(int code) async {
    try {
      final url = 'http://${widget.nodeRedIp}/plc';
      print('Operador: Intentando enviar código $code a: $url');
      
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'User-Agent': 'Flutter-App/1.0',
        },
        body: 'valor=$code',
      ).timeout(Duration(seconds: 10));

      print('Operador: Respuesta recibida - Status: ${response.statusCode}');
      print('Operador: Cuerpo de respuesta: ${response.body}');

      if (response.statusCode == 200) {
        print('Operador: Código $code enviado exitosamente a Node-RED');
      } else {
        print('Operador: Error al enviar a Node-RED: ${response.statusCode}');
        print('Operador: Respuesta de error: ${response.body}');
      }
    } catch (e) {
      print('Operador: Error de conexión con Node-RED: $e');
      print('Operador: Tipo de error: ${e.runtimeType}');
    }
  }

  // Función para enviar comandos de marcha/paro del operador
  Future<void> _sendOperatorCommands() async {
    try {
      final url = 'http://${widget.nodeRedIp}/plc-operator';
      print('Operador: Enviando comandos a: $url');
      
      final body = {
        'marcha': _marchaActiva.toString(),
        'paro': _paroActivo.toString(),
      };
      
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'User-Agent': 'Flutter-App/1.0',
        },
        body: body.entries.map((e) => '${e.key}=${e.value}').join('&'),
      ).timeout(Duration(seconds: 10));

      print('Operador: Comandos enviados - Status: ${response.statusCode}');
      print('Operador: Respuesta: ${response.body}');

      if (response.statusCode == 200) {
        print('Operador: Comandos enviados exitosamente');
      } else {
        print('Operador: Error al enviar comandos: ${response.statusCode}');
      }
    } catch (e) {
      print('Operador: Error enviando comandos: $e');
    }
  }

  // Función para manejar el botón de marcha del operador
  void _toggleMarcha() {
    setState(() {
      _marchaActiva = !_marchaActiva;
      if (_marchaActiva) {
        _paroActivo = false;
      }
    });
    _sendOperatorCommands();
  }

  // Función para manejar el botón de paro del operador
  void _toggleParo() {
    setState(() {
      _paroActivo = !_paroActivo;
      if (_paroActivo) {
        _marchaActiva = false;
      }
    });
    _sendOperatorCommands();
  }

  Future<void> _logout() async {
    // Detener el envío automático
    _sendTimer?.cancel();
    setState(() {
      _isSending = false;
    });

    // Enviar código 0 (cerrar sesión) a Node-RED
    await _sendToNodeRed(0);
    
    // Regresar a la página principal
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _sendTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Panel del Operador'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, // Deshabilitar botón de retroceso
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.shade50, Colors.white],
          ),
        ),
        child: Column(
          children: [
            // Header con información del operador
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 64,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'OPERADOR',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Sesión Activa',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Panel de código (más compacto)
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.2),
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.security,
                            color: Colors.green,
                            size: 40,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Código de Acceso',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          SizedBox(height: 8),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '1',
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Enviando continuamente a Node-RED',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Panel de control del operador (más compacto)
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.2),
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.control_camera,
                                color: Colors.green,
                                size: 28,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Control Operador',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          
                          // Botones de marcha y paro
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _toggleMarcha,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _marchaActiva ? Colors.green : Colors.grey,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: Icon(_marchaActiva ? Icons.play_arrow : Icons.play_arrow_outlined, size: 18),
                                  label: Text(
                                    'MARCHA',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _toggleParo,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _paroActivo ? Colors.red : Colors.grey,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: Icon(_paroActivo ? Icons.stop : Icons.stop_outlined, size: 18),
                                  label: Text(
                                    'PARO',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          
                          SizedBox(height: 10),
                          
                          // Estado de los botones
                          Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      'MARCHA',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      _marchaActiva ? 'TRUE' : 'FALSE',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: _marchaActiva ? Colors.green : Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  children: [
                                    Text(
                                      'PARO',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      _paroActivo ? 'TRUE' : 'FALSE',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: _paroActivo ? Colors.red : Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Botón de cerrar sesión
                    Container(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _logout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: Icon(Icons.logout, size: 18),
                        label: Text(
                          'Cerrar Sesión',
                          style: TextStyle(fontSize: 15),
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 12),
                    
                    // Información de estado (más compacta)
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info, color: Colors.blue.shade700, size: 16),
                              SizedBox(width: 6),
                              Text(
                                'Estado de Conexión',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Node-RED: ${widget.nodeRedIp}:1880',
                            style: TextStyle(color: Colors.blue.shade700, fontSize: 12),
                          ),
                          Text(
                            'Envío automático: Cada 2 segundos',
                            style: TextStyle(color: Colors.blue.shade700, fontSize: 12),
                          ),
                          Text(
                            'Código enviado: 1',
                            style: TextStyle(color: Colors.blue.shade700, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    
                    // Espacio adicional al final para evitar desbordamiento
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
