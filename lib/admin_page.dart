import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AdminPage extends StatefulWidget {
  final String nodeRedIp;

  AdminPage({required this.nodeRedIp});

  @override
  _AdminPageState createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  Timer? _sendTimer;
  bool _isSending = true;
  
  // Controladores para los campos numéricos
  final TextEditingController _velocidadBandaDosificadoController = TextEditingController(text: "100");
  final TextEditingController _velocidadBandaEntradaController = TextEditingController(text: "150");
  final TextEditingController _spAlturaEjeZController = TextEditingController(text: "50");
  
  // Nuevos controladores para las variables del PLC
  final TextEditingController _spEjeZController = TextEditingController(text: "150.5");
  final TextEditingController _spBandaEntradaController = TextEditingController(text: "75.0");
  final TextEditingController _spTotalBotellasController = TextEditingController(text: "1000");
  final TextEditingController _spNumBotellasXloteController = TextEditingController(text: "100");
  
  // Estado para los botones de marcha/paro
  bool _marchaActiva = false;
  bool _paroActivo = true;

  @override
  void initState() {
    super.initState();
    _startSending();
  }

  void _startSending() {
    // Enviar inmediatamente al abrir la página
    _sendToNodeRed(2);
    
    // Configurar timer para enviar cada 2 segundos
    _sendTimer = Timer.periodic(Duration(seconds: 2), (timer) {
      if (_isSending) {
        _sendToNodeRed(2);
      }
    });
  }

  Future<void> _sendToNodeRed(int code) async {
    try {
      final url = 'http://${widget.nodeRedIp}/plc';
      print('Administrador: Intentando enviar código $code a: $url');
      
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'User-Agent': 'Flutter-App/1.0',
        },
        body: 'valor=$code',
      ).timeout(Duration(seconds: 10));

      print('Administrador: Respuesta recibida - Status: ${response.statusCode}');
      print('Administrador: Cuerpo de respuesta: ${response.body}');

      if (response.statusCode == 200) {
        print('Administrador: Código $code enviado exitosamente a Node-RED');
      } else {
        print('Administrador: Error al enviar a Node-RED: ${response.statusCode}');
        print('Administrador: Respuesta de error: ${response.body}');
      }
    } catch (e) {
      print('Administrador: Error de conexión con Node-RED: $e');
      print('Administrador: Tipo de error: ${e.runtimeType}');
    }
  }

  // Función para enviar parámetros del PLC
  Future<void> _sendPlcParameters() async {
    try {
      final url = 'http://${widget.nodeRedIp}/plc-params';
      print('Administrador: Enviando parámetros PLC a: $url');
      
      final body = {
        'velocidadBandaDosificado': _velocidadBandaDosificadoController.text,
        'velocidadBandaEntrada': _velocidadBandaEntradaController.text,
        'spAlturaEjeZ': _spAlturaEjeZController.text,
        'spEjeZ': _spEjeZController.text,
        'spBandaEntrada': _spBandaEntradaController.text,
        'spTotalBotellas': _spTotalBotellasController.text,
        'spNumBotellasXlote': _spNumBotellasXloteController.text,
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

      print('Administrador: Parámetros PLC enviados - Status: ${response.statusCode}');
      print('Administrador: Respuesta: ${response.body}');

      if (response.statusCode == 200) {
        print('Administrador: Parámetros PLC enviados exitosamente');
      } else {
        print('Administrador: Error al enviar parámetros PLC: ${response.statusCode}');
      }
    } catch (e) {
      print('Administrador: Error enviando parámetros PLC: $e');
    }
  }

  // Función para manejar el botón de marcha
  void _toggleMarcha() {
    setState(() {
      _marchaActiva = !_marchaActiva;
      if (_marchaActiva) {
        _paroActivo = false;
      }
    });
    _sendPlcParameters();
  }

  // Función para manejar el botón de paro
  void _toggleParo() {
    setState(() {
      _paroActivo = !_paroActivo;
      if (_paroActivo) {
        _marchaActiva = false;
      }
    });
    _sendPlcParameters();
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
    _velocidadBandaDosificadoController.dispose();
    _velocidadBandaEntradaController.dispose();
    _spAlturaEjeZController.dispose();
    _spEjeZController.dispose();
    _spBandaEntradaController.dispose();
    _spTotalBotellasController.dispose();
    _spNumBotellasXloteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Panel del Administrador'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, // Deshabilitar botón de retroceso
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.orange.shade50, Colors.white],
          ),
        ),
        child: Column(
          children: [
            // Header con información del administrador
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.admin_panel_settings,
                    color: Colors.white,
                    size: 64,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'ADMINISTRADOR',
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
                 padding: EdgeInsets.all(24),
                 child: Column(
                   children: [
                     // Panel de código de acceso
                     Container(
                       padding: EdgeInsets.all(24),
                       decoration: BoxDecoration(
                         color: Colors.white,
                         borderRadius: BorderRadius.circular(20),
                         boxShadow: [
                           BoxShadow(
                             color: Colors.orange.withOpacity(0.2),
                             blurRadius: 10,
                             offset: Offset(0, 5),
                           ),
                         ],
                       ),
                       child: Column(
                         children: [
                           Icon(
                             Icons.security,
                             color: Colors.orange,
                             size: 40,
                           ),
                           SizedBox(height: 12),
                           Text(
                             'Código de Acceso',
                             style: TextStyle(
                               fontSize: 16,
                               fontWeight: FontWeight.bold,
                               color: Colors.grey.shade700,
                             ),
                           ),
                           SizedBox(height: 12),
                           Container(
                             padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                             decoration: BoxDecoration(
                               color: Colors.orange,
                               borderRadius: BorderRadius.circular(12),
                             ),
                             child: Text(
                               '2',
                               style: TextStyle(
                                 fontSize: 36,
                                 fontWeight: FontWeight.bold,
                                 color: Colors.white,
                               ),
                             ),
                           ),
                           SizedBox(height: 12),
                           Text(
                             'Enviando continuamente a Node-RED',
                             style: TextStyle(
                               fontSize: 12,
                               color: Colors.grey.shade600,
                             ),
                           ),
                         ],
                       ),
                     ),
                     
                     SizedBox(height: 24),
                     
                     // Panel de control del PLC
                     Container(
                       padding: EdgeInsets.all(24),
                       decoration: BoxDecoration(
                         color: Colors.white,
                         borderRadius: BorderRadius.circular(20),
                         boxShadow: [
                           BoxShadow(
                             color: Colors.blue.withOpacity(0.2),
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
                                 Icons.settings,
                                 color: Colors.blue,
                                 size: 32,
                               ),
                               SizedBox(width: 12),
                               Text(
                                 'Control PLC',
                                 style: TextStyle(
                                   fontSize: 20,
                                   fontWeight: FontWeight.bold,
                                   color: Colors.grey.shade700,
                                 ),
                               ),
                             ],
                           ),
                           SizedBox(height: 20),
                           
                           // Campos numéricos
                           TextField(
                             controller: _velocidadBandaDosificadoController,
                             keyboardType: TextInputType.number,
                             decoration: InputDecoration(
                               labelText: 'Velocidad Banda Dosificado',
                               hintText: 'Ingrese velocidad (rpm)',
                               border: OutlineInputBorder(),
                               prefixIcon: Icon(Icons.speed),
                             ),
                             onChanged: (value) => _sendPlcParameters(),
                           ),
                           SizedBox(height: 16),
                           
                           TextField(
                             controller: _velocidadBandaEntradaController,
                             keyboardType: TextInputType.number,
                             decoration: InputDecoration(
                               labelText: 'Velocidad Banda Entrada',
                               hintText: 'Ingrese velocidad (rpm)',
                               border: OutlineInputBorder(),
                               prefixIcon: Icon(Icons.speed),
                             ),
                             onChanged: (value) => _sendPlcParameters(),
                           ),
                           SizedBox(height: 16),
                           
                           TextField(
                             controller: _spAlturaEjeZController,
                             keyboardType: TextInputType.number,
                             decoration: InputDecoration(
                               labelText: 'SP Altura Eje Z',
                               hintText: 'Ingrese altura (mm)',
                               border: OutlineInputBorder(),
                               prefixIcon: Icon(Icons.height),
                             ),
                             onChanged: (value) => _sendPlcParameters(),
                           ),
                           SizedBox(height: 16),
                           
                           // Nuevos campos para las variables del PLC
                           TextField(
                             controller: _spEjeZController,
                             keyboardType: TextInputType.numberWithOptions(decimal: true),
                             decoration: InputDecoration(
                               labelText: 'Setpoint Eje Z (mm)',
                               hintText: 'Ingrese setpoint eje Z',
                               border: OutlineInputBorder(),
                               prefixIcon: Icon(Icons.vertical_align_center),
                             ),
                             onChanged: (value) => _sendPlcParameters(),
                           ),
                           SizedBox(height: 16),
                           
                           TextField(
                             controller: _spBandaEntradaController,
                             keyboardType: TextInputType.numberWithOptions(decimal: true),
                             decoration: InputDecoration(
                               labelText: 'Velocidad Banda Entrada (rpm)',
                               hintText: 'Ingrese velocidad banda entrada',
                               border: OutlineInputBorder(),
                               prefixIcon: Icon(Icons.speed),
                             ),
                             onChanged: (value) => _sendPlcParameters(),
                           ),
                           SizedBox(height: 16),
                           
                           TextField(
                             controller: _spTotalBotellasController,
                             keyboardType: TextInputType.number,
                             decoration: InputDecoration(
                               labelText: 'Total Botellas',
                               hintText: 'Ingrese total de botellas',
                               border: OutlineInputBorder(),
                               prefixIcon: Icon(Icons.inventory),
                             ),
                             onChanged: (value) => _sendPlcParameters(),
                           ),
                           SizedBox(height: 16),
                           
                           TextField(
                             controller: _spNumBotellasXloteController,
                             keyboardType: TextInputType.number,
                             decoration: InputDecoration(
                               labelText: 'Botellas por Lote',
                               hintText: 'Ingrese botellas por lote',
                               border: OutlineInputBorder(),
                               prefixIcon: Icon(Icons.local_shipping),
                             ),
                             onChanged: (value) => _sendPlcParameters(),
                           ),
                           SizedBox(height: 24),
                           
                           // Botones de marcha y paro
                           Row(
                             children: [
                               Expanded(
                                 child: ElevatedButton.icon(
                                   onPressed: _toggleMarcha,
                                   style: ElevatedButton.styleFrom(
                                     backgroundColor: _marchaActiva ? Colors.green : Colors.grey,
                                     foregroundColor: Colors.white,
                                     padding: EdgeInsets.symmetric(vertical: 16),
                                     shape: RoundedRectangleBorder(
                                       borderRadius: BorderRadius.circular(12),
                                     ),
                                   ),
                                   icon: Icon(_marchaActiva ? Icons.play_arrow : Icons.play_arrow_outlined, size: 24),
                                   label: Text(
                                     'MARCHA',
                                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                   ),
                                 ),
                               ),
                               SizedBox(width: 16),
                               Expanded(
                                 child: ElevatedButton.icon(
                                   onPressed: _toggleParo,
                                   style: ElevatedButton.styleFrom(
                                     backgroundColor: _paroActivo ? Colors.red : Colors.grey,
                                     foregroundColor: Colors.white,
                                     padding: EdgeInsets.symmetric(vertical: 16),
                                     shape: RoundedRectangleBorder(
                                       borderRadius: BorderRadius.circular(12),
                                     ),
                                   ),
                                   icon: Icon(_paroActivo ? Icons.stop : Icons.stop_outlined, size: 24),
                                   label: Text(
                                     'PARO',
                                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                   ),
                                 ),
                               ),
                             ],
                           ),
                           
                           SizedBox(height: 16),
                           
                           // Estado de los botones
                           Container(
                             padding: EdgeInsets.all(12),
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
                                       style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                     ),
                                     Text(
                                       _marchaActiva ? 'TRUE' : 'FALSE',
                                       style: TextStyle(
                                         fontSize: 14,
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
                                       style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                     ),
                                     Text(
                                       _paroActivo ? 'TRUE' : 'FALSE',
                                       style: TextStyle(
                                         fontSize: 14,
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
                     
                     SizedBox(height: 24),
                    
                    // Botón de cerrar sesión
                    Container(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _logout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: Icon(Icons.logout, size: 24),
                        label: Text(
                          'Cerrar Sesión',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 24),
                    
                    // Información de estado
                    Container(
                      padding: EdgeInsets.all(16),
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
                              Icon(Icons.info, color: Colors.blue.shade700),
                              SizedBox(width: 8),
                              Text(
                                'Estado de Conexión',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Node-RED: ${widget.nodeRedIp}:1880',
                            style: TextStyle(color: Colors.blue.shade700),
                          ),
                          Text(
                            'Envío automático: Cada 2 segundos',
                            style: TextStyle(color: Colors.blue.shade700),
                          ),
                          Text(
                            'Código enviado: 2',
                            style: TextStyle(color: Colors.blue.shade700),
                          ),
                        ],
                      ),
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
}
