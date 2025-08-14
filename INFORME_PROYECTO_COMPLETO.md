# INFORME COMPLETO DEL PROYECTO: SISTEMA DE RECONOCIMIENTO FACIAL PARA CONTROL DE PLC

## 1. RESUMEN EJECUTIVO

### 1.1 Descripción del Proyecto
El proyecto **temp_comunicaciones** es un sistema integral de reconocimiento facial desarrollado en Flutter que permite la identificación de operadores y administradores para el control de un PLC Siemens S7-1200 en una línea de etiquetado industrial. El sistema implementa un flujo completo desde la captura facial hasta la comunicación con el controlador industrial.

### 1.2 Objetivos Alcanzados
- ✅ Sistema de reconocimiento facial funcional
- ✅ Registro diferenciado de operadores y administradores
- ✅ Comunicación bidireccional con PLC vía Node-RED
- ✅ Interfaz de usuario intuitiva y responsiva
- ✅ Control de parámetros industriales
- ✅ Sistema de comandos de marcha/paro

### 1.3 Tecnologías Implementadas
- **Frontend**: Flutter 3.0+
- **Reconocimiento Facial**: Google ML Kit + TensorFlow Lite
- **Comunicación**: Node-RED + HTTP REST API
- **PLC**: Siemens S7-1200 con protocolo S7
- **Almacenamiento**: SharedPreferences (local)

## 2. ARQUITECTURA DEL SISTEMA

### 2.1 Diagrama de Arquitectura
```
[Dispositivo Android] ←→ [Aplicación Flutter] ←→ [Node-RED] ←→ [PLC S7-1200]
                              ↓
                       [Reconocimiento Facial]
                              ↓
                       [Almacenamiento Local]
```

### 2.2 Componentes Principales

#### 2.2.1 Aplicación Flutter
- **main.dart**: Punto de entrada y navegación principal
- **face_service.dart**: Servicio de reconocimiento facial
- **admin_page.dart**: Panel de control del administrador
- **operator_page.dart**: Panel de control del operador
- **register_page.dart**: Registro de nuevos usuarios
- **recognize_page.dart**: Página de reconocimiento
- **permission_service.dart**: Gestión de permisos

#### 2.2.2 Node-RED Flow
- **Comunicacion3PNodeRed.json**: Configuración completa del puente de comunicación
- **3 Endpoints HTTP**: `/plc`, `/plc-params`, `/plc-operator`
- **Conexión S7**: Comunicación directa con PLC

#### 2.2.3 PLC Siemens S7-1200
- **IP**: 192.168.0.1
- **Variables de Control**: 8 variables principales
- **Protocolo**: S7 (ISO-on-TCP)

## 3. FUNCIONALIDADES DETALLADAS

### 3.1 Sistema de Reconocimiento Facial

#### 3.1.1 Características Técnicas
- **Algoritmo**: Extracción de características basada en luminosidad y color
- **Resolución**: 32x32 píxeles (optimizada para rendimiento)
- **Características**: 21 características totales (5 globales + 16 regionales)
- **Threshold**: 0.1 (configurable para ajustar sensibilidad)
- **Almacenamiento**: Embeddings locales en SharedPreferences

#### 3.1.2 Proceso de Registro
1. Captura de imagen facial
2. Detección de rostro con Google ML Kit
3. Extracción de características
4. Almacenamiento local del embedding
5. Asignación de rol (Operador/Administrador)

#### 3.1.3 Proceso de Reconocimiento
1. Captura continua de video
2. Detección de rostros en tiempo real
3. Comparación con embeddings almacenados
4. Cálculo de similitud (distancia euclidiana)
5. Clasificación según threshold

### 3.2 Sistema de Comunicación

#### 3.2.1 Protocolo de Comunicación
- **Protocolo**: HTTP REST API
- **Formato**: application/x-www-form-urlencoded
- **Frecuencia**: Envío cada 2 segundos
- **Timeout**: 10 segundos por petición

#### 3.2.2 Endpoints Implementados

**Endpoint `/plc` (Reconocimiento)**
```http
POST /plc
Content-Type: application/x-www-form-urlencoded
Body: valor=0|1|2
```
- **0**: No reconocido
- **1**: Operador reconocido
- **2**: Administrador reconocido

**Endpoint `/plc-params` (Parámetros Admin)**
```http
POST /plc-params
Body: velocidadBandaDosificado=100&velocidadBandaEntrada=150&...
```

**Endpoint `/plc-operator` (Comandos Operador)**
```http
POST /plc-operator
Body: marcha=true&paro=false
```

### 3.3 Panel de Administrador

#### 3.3.1 Funcionalidades
- **Control de Parámetros Industriales**:
  - Velocidad banda dosificado (rpm)
  - Velocidad banda entrada (rpm)
  - Setpoint altura eje Z (mm)
  - Setpoint eje Z (mm)
  - Setpoint banda entrada (rpm)
  - Total botellas (unidades)
  - Botellas por lote (unidades)

- **Control de Comandos**:
  - Botón de marcha (boolean)
  - Botón de paro (boolean)

#### 3.3.2 Características Técnicas
- Envío automático cada 2 segundos
- Validación de rangos de valores
- Feedback visual de estado de conexión
- Logs detallados para debugging

### 3.4 Panel de Operador

#### 3.4.1 Funcionalidades
- **Comandos Básicos**:
  - Marcha/Paro del sistema
  - Control de emergencia

- **Monitoreo**:
  - Estado de reconocimiento
  - Estado de conexión

#### 3.4.2 Características Técnicas
- Interfaz simplificada
- Comandos de emergencia prioritarios
- Feedback inmediato de acciones

## 4. CONFIGURACIÓN TÉCNICA

### 4.1 Dependencias del Proyecto

#### 4.1.1 Dependencias Principales
```yaml
dependencies:
  flutter: sdk: flutter
  camera: ^0.11.2                    # Captura de cámara
  google_mlkit_face_detection: ^0.13.1  # Detección facial
  image: ^4.5.4                      # Procesamiento de imágenes
  path_provider: ^2.1.5              # Gestión de archivos
  shared_preferences: ^2.5.3         # Almacenamiento local
  http: ^1.5.0                       # Comunicación HTTP
  permission_handler: ^12.0.1        # Gestión de permisos
```

#### 4.1.2 Configuración Android
```kotlin
compileSdk = 36
ndkVersion = "27.0.12077973"
minSdkVersion = 21
targetSdkVersion = 36
```

### 4.2 Configuración Node-RED

#### 4.2.1 Módulos Requeridos
- `node-red-contrib-s7`: v3.1.0
- Módulos estándar de Node-RED

#### 4.2.2 Configuración PLC
```json
{
  "endpoint": "fb17b737e6455dfa",
  "ip": "192.168.0.1",
  "puerto": 102,
  "rack": 0,
  "slot": 1,
  "protocolo": "iso-on-tcp"
}
```

### 4.3 Variables del PLC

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

## 5. INSTALACIÓN Y DESPLIEGUE

### 5.1 Requisitos del Sistema

#### 5.1.1 Desarrollo
- Flutter SDK 3.0.0+
- Android Studio / VS Code
- Node.js 16+
- Node-RED

#### 5.1.2 Producción
- Dispositivo Android 5.0+ (API 21)
- Cámara frontal funcional
- Conectividad de red
- PLC Siemens S7-1200 configurado

### 5.2 Proceso de Instalación

#### 5.2.1 Aplicación Flutter
```bash
# Clonar proyecto
git clone [repositorio]
cd temp_comunicaciones

# Instalar dependencias
flutter pub get

# Compilar APK
flutter build apk --release

# Instalar en dispositivo
flutter install
```

#### 5.2.2 Node-RED
```bash
# Instalar Node-RED
npm install -g node-red

# Ejecutar Node-RED
node-red

# Importar flow
# 1. Abrir http://localhost:1880
# 2. Menú → Import
# 3. Seleccionar Comunicacion3PNodeRed.json
# 4. Deploy
```

### 5.3 Configuración de Red

#### 5.3.1 Configuración IP
- **PLC**: 192.168.0.1
- **Node-RED**: 192.168.100.75:1880
- **Aplicación**: Configurable en tiempo de ejecución

#### 5.3.2 Puertos Requeridos
- **Node-RED**: 1880 (HTTP)
- **PLC**: 102 (S7 Protocol)

## 6. PRUEBAS Y VALIDACIÓN

### 6.1 Pruebas de Reconocimiento Facial

#### 6.1.1 Pruebas de Registro
- ✅ Registro exitoso de operador
- ✅ Registro exitoso de administrador
- ✅ Validación de calidad de imagen
- ✅ Almacenamiento persistente

#### 6.1.2 Pruebas de Reconocimiento
- ✅ Reconocimiento correcto de usuarios registrados
- ✅ Rechazo de usuarios no registrados
- ✅ Tolerancia a variaciones de iluminación
- ✅ Rendimiento en tiempo real

### 6.2 Pruebas de Comunicación

#### 6.2.1 Pruebas de Conectividad
- ✅ Conexión HTTP con Node-RED
- ✅ Conexión S7 con PLC
- ✅ Manejo de timeouts
- ✅ Reconexión automática

#### 6.2.2 Pruebas de Datos
- ✅ Envío correcto de códigos de reconocimiento
- ✅ Envío correcto de parámetros
- ✅ Envío correcto de comandos
- ✅ Validación de rangos de valores

### 6.3 Pruebas de Integración

#### 6.3.1 Flujo Completo
- ✅ Reconocimiento → Node-RED → PLC
- ✅ Panel Admin → Parámetros → PLC
- ✅ Panel Operador → Comandos → PLC

#### 6.3.2 Pruebas de Estrés
- ✅ Funcionamiento continuo 24/7
- ✅ Múltiples usuarios simultáneos
- ✅ Recuperación ante fallos de red

## 7. MANTENIMIENTO Y SOPORTE

### 7.1 Logs y Monitoreo

#### 7.1.1 Logs de Aplicación
- Logs detallados de reconocimiento facial
- Logs de comunicación HTTP
- Logs de errores y excepciones
- Logs de rendimiento

#### 7.1.2 Logs de Node-RED
- Debug nodes para monitoreo
- Logs de conexión S7
- Logs de procesamiento de datos

### 7.2 Mantenimiento Preventivo

#### 7.2.1 Aplicación Flutter
- Limpieza periódica de embeddings
- Actualización de modelos de ML
- Optimización de rendimiento

#### 7.2.2 Node-RED
- Monitoreo de conexión PLC
- Verificación de endpoints
- Backup de configuración

### 7.3 Resolución de Problemas

#### 7.3.1 Problemas Comunes
- **Reconocimiento fallido**: Ajustar threshold
- **Conexión perdida**: Verificar red y IPs
- **PLC no responde**: Verificar configuración S7

#### 7.3.2 Herramientas de Diagnóstico
- Scripts de prueba de conectividad
- Herramientas de monitoreo de red
- Logs detallados en todos los componentes

## 8. CONCLUSIONES Y RECOMENDACIONES

### 8.1 Logros Alcanzados
- ✅ Sistema de reconocimiento facial funcional y confiable
- ✅ Comunicación estable con PLC industrial
- ✅ Interfaz de usuario intuitiva y responsiva
- ✅ Arquitectura escalable y mantenible
- ✅ Documentación completa del sistema

### 8.2 Beneficios del Sistema
- **Seguridad**: Control de acceso basado en reconocimiento facial
- **Eficiencia**: Automatización de procesos industriales
- **Flexibilidad**: Configuración remota de parámetros
- **Trazabilidad**: Registro de operaciones y usuarios

### 8.3 Recomendaciones Futuras

#### 8.3.1 Mejoras Técnicas
- Implementar autenticación biométrica adicional
- Añadir encriptación de comunicaciones
- Optimizar algoritmos de reconocimiento
- Implementar backup automático de datos

#### 8.3.2 Expansión de Funcionalidades
- Dashboard web para monitoreo remoto
- Sistema de alertas y notificaciones
- Integración con sistemas MES/ERP
- Análisis de datos y reportes

### 8.4 Impacto en la Operación
El sistema implementado proporciona una solución robusta y confiable para el control de acceso y operación de la línea de etiquetado, mejorando significativamente la seguridad, eficiencia y trazabilidad de las operaciones industriales.

---

**Documento generado**: $(Get-Date -Format "dd/MM/yyyy HH:mm")
**Versión del proyecto**: 1.0.0
**Estado**: Completado y funcional
