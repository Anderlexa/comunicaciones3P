# Sistema de Reconocimiento Facial para Control de PLC

## 🎯 Descripción

Sistema integral de reconocimiento facial desarrollado en Flutter que permite la identificación de operadores y administradores para el control de un PLC Siemens S7-1200 en una línea de etiquetado industrial.

## ✨ Características Principales

- 🔐 **Reconocimiento Facial**: Identificación automática de usuarios
- 👥 **Roles Diferenciados**: Operador y Administrador
- 🏭 **Control Industrial**: Comunicación directa con PLC Siemens S7-1200
- 📱 **Interfaz Intuitiva**: Aplicación móvil desarrollada en Flutter
- 🔄 **Comunicación en Tiempo Real**: Node-RED como puente de comunicación
- ⚙️ **Control de Parámetros**: Configuración remota de variables industriales

## 🏗️ Arquitectura del Sistema

```
[Dispositivo Android] ←→ [Aplicación Flutter] ←→ [Node-RED] ←→ [PLC S7-1200]
                              ↓
                       [Reconocimiento Facial]
                              ↓
                       [Almacenamiento Local]
```

## 🛠️ Tecnologías Utilizadas

- **Frontend**: Flutter 3.0+
- **Reconocimiento Facial**: Google ML Kit + TensorFlow Lite
- **Comunicación**: Node-RED + HTTP REST API
- **PLC**: Siemens S7-1200 con protocolo S7
- **Almacenamiento**: SharedPreferences (local)

## 📋 Requisitos Previos

### Desarrollo
- Flutter SDK 3.0.0+
- Android Studio / VS Code
- Node.js 16+
- Node-RED

### Producción
- Dispositivo Android 5.0+ (API 21)
- Cámara frontal funcional
- Conectividad de red
- PLC Siemens S7-1200 configurado

## 🚀 Instalación

### 1. Clonar el Repositorio
```bash
git clone https://github.com/[TU_USUARIO]/comunicaciones3P.git
cd comunicaciones3P
```

### 2. Instalar Dependencias Flutter
```bash
flutter pub get
```

### 3. Configurar Node-RED
```bash
# Instalar Node-RED globalmente
npm install -g node-red

# Ejecutar Node-RED
node-red
```

### 4. Importar Flow de Node-RED
1. Abrir Node-RED en el navegador: `http://localhost:1880`
2. Ir a Menú → Import
3. Seleccionar el archivo `Comunicacion3PNodeRed.json`
4. Hacer clic en "Import" y luego "Deploy"

### 5. Compilar y Ejecutar
```bash
# Compilar APK
flutter build apk --release

# Instalar en dispositivo
flutter install
```

## 📖 Documentación

- **[DOCUMENTACION_NODE-RED.md](DOCUMENTACION_NODE-RED.md)**: Documentación completa del flow de Node-RED
- **[INFORME_PROYECTO_COMPLETO.md](INFORME_PROYECTO_COMPLETO.md)**: Informe técnico detallado del proyecto

## 🔧 Configuración

### Configuración de Red
- **PLC**: 192.168.0.1
- **Node-RED**: 192.168.100.75:1880 (configurable)
- **Puertos**: 1880 (HTTP), 102 (S7 Protocol)

### Variables del PLC
| Variable | Dirección | Tipo | Descripción |
|----------|-----------|------|-------------|
| usuario | DB18,WORD0 | WORD | Resultado reconocimiento |
| paro | DB16,X0.3 | BOOL | Comando paro |
| marcha | DB16,X0.0 | BOOL | Comando marcha |
| spBandaEtiquetado | DB13,REAL12 | REAL | Velocidad banda etiquetado |
| spEjeZ | DB13,REAL8 | REAL | Altura eje Z |
| spBandaEntrada | DB13,REAL58 | REAL | Velocidad banda entrada |
| spTotalBotellas | DB13,WORD22 | WORD | Total botellas |
| spNumBotellasXlote | DB13,WORD20 | WORD | Botellas por lote |

## 📱 Uso de la Aplicación

### Registro de Usuarios
1. Abrir la aplicación
2. Otorgar permisos de cámara
3. Configurar IP de Node-RED
4. Registrar operador o administrador

### Reconocimiento
- La aplicación detecta automáticamente rostros
- Envía códigos de identificación al PLC:
  - `0`: No reconocido
  - `1`: Operador reconocido
  - `2`: Administrador reconocido

### Paneles de Control
- **Panel Operador**: Comandos básicos (marcha/paro)
- **Panel Administrador**: Control completo de parámetros industriales

## 🔍 Endpoints API

### `/plc` (Reconocimiento)
```http
POST /plc
Content-Type: application/x-www-form-urlencoded
Body: valor=0|1|2
```

### `/plc-params` (Parámetros Admin)
```http
POST /plc-params
Body: velocidadBandaDosificado=100&velocidadBandaEntrada=150&...
```

### `/plc-operator` (Comandos Operador)
```http
POST /plc-operator
Body: marcha=true&paro=false
```

## 🧪 Pruebas

El proyecto incluye scripts de prueba:
- `test_connection.ps1`: Prueba de conectividad
- `test_node_red.ps1`: Prueba de endpoints Node-RED

## 📊 Estado del Proyecto

- ✅ Sistema de reconocimiento facial funcional
- ✅ Comunicación estable con PLC
- ✅ Interfaz de usuario completa
- ✅ Documentación técnica
- ✅ Pruebas de integración

## 🤝 Contribución

1. Fork el proyecto
2. Crear una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abrir un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## 👨‍💻 Autor

Desarrollado para control industrial con reconocimiento facial.

## 📞 Soporte

Para soporte técnico o consultas sobre el proyecto, crear un issue en este repositorio.

---

⭐ **Si este proyecto te resulta útil, ¡dale una estrella al repositorio!**
