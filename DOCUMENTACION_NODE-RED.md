# Documentación del Flow de Node-RED - Comunicacion3PNodeRed.json

## Descripción General

El archivo `Comunicacion3PNodeRed.json` contiene la configuración completa del flow de Node-RED que actúa como puente de comunicación entre la aplicación Flutter de reconocimiento facial y el PLC Siemens S7-1200 de la etiquetadora. Este flow implementa tres endpoints HTTP principales para manejar diferentes tipos de comunicación.

## Estructura del Flow

### 1. Endpoint Principal de Reconocimiento Facial (`/plc`)

**Nodos involucrados:**
- **HTTP In**: `http-in` - Recibe POST en `/plc`
- **Function**: `function-process` - Procesa el valor de reconocimiento
- **Debug**: `debug-output` - Visualización de datos
- **S7 Out**: `72246af705c2909a` - Envía a variable `usuario` del PLC
- **HTTP Response**: `http-response` - Respuesta HTTP

**Funcionalidad:**
- Recibe el resultado del reconocimiento facial desde la app Flutter
- Procesa valores: 0 (No reconocido), 1 (Operador), 2 (Administrador)
- Envía el valor procesado a la variable `usuario` en el PLC (DB18,WORD0)

**Código de procesamiento:**
```javascript
// Extraer el valor del POST
msg.payload = parseInt(msg.payload.valor);

// Agregar etiqueta según el valor
switch(msg.payload) {
    case 0: msg.label = "No reconocido"; break;
    case 1: msg.label = "Operador"; break;
    case 2: msg.label = "Administrador"; break;
    default: msg.label = "Desconocido";
}
```

### 2. Endpoint de Parámetros del Administrador (`/plc-params`)

**Nodos involucrados:**
- **HTTP In**: `02e181b4c9cc8fa8` - Recibe POST en `/plc-params`
- **Function**: `bb61a84675bd0ae8` - Procesa parámetros
- **Function**: `d0747fb369cd5100` - Separa variables
- **Debug**: `39690957a62dc7ed` - Visualización
- **HTTP Response**: `c318963460f573d0` - Respuesta HTTP
- **Múltiples S7 Out**: Envían variables individuales al PLC

**Variables procesadas:**
- `velocidadBandaDosificado` → `spBandaEtiquetado` (DB13,REAL12)
- `velocidadBandaEntrada` → `spBandaEntrada` (DB13,REAL58)
- `spAlturaEjeZ` → `spEjeZ` (DB13,REAL8)
- `spTotalBotellas` → `spTotalBotellas` (DB13,WORD22)
- `spNumBotellasXlote` → `spNumBotellasXlote` (DB13,WORD20)
- `marcha` → `marcha` (DB16,X0.0)
- `paro` → `paro` (DB16,X0.3)

### 3. Endpoint de Comandos del Operador (`/plc-operator`)

**Nodos involucrados:**
- **HTTP In**: `9d03269d41d1920f` - Recibe POST en `/plc-operator`
- **Function**: `2284e7047f41f482` - Procesa comandos
- **HTTP Response**: `e3ab21cad5c08d32` - Respuesta HTTP
- **S7 Out**: `2efe83bfb3d8e4c5` y `2000167bebb9cfd1` - Envían comandos

**Funcionalidad:**
- Permite al operador enviar comandos básicos (marcha/paro)
- Envía directamente a las variables de control del PLC

## Configuración del PLC (S7 Endpoint)

**Endpoint**: `fb17b737e6455dfa`
- **IP**: 192.168.0.1
- **Puerto**: 102
- **Rack**: 0
- **Slot**: 1
- **Nombre**: E04_ETIQUETADORA

**Tabla de Variables:**
| Variable | Dirección PLC | Tipo | Descripción |
|----------|---------------|------|-------------|
| usuario | DB18,WORD0 | WORD | Resultado reconocimiento facial |
| paro | DB16,X0.3 | BOOL | Comando de paro |
| marcha | DB16,X0.0 | BOOL | Comando de marcha |
| spBandaEtiquetado | DB13,REAL12 | REAL | Setpoint velocidad banda etiquetado |
| spEjeZ | DB13,REAL8 | REAL | Setpoint altura eje Z |
| spBandaEntrada | DB13,REAL58 | REAL | Setpoint velocidad banda entrada |
| spTotalBotellas | DB13,WORD22 | WORD | Setpoint total botellas |
| spNumBotellasXlote | DB13,WORD20 | WORD | Setpoint botellas por lote |

## Configuración de Comunicación

- **Protocolo**: ISO-on-TCP
- **Ciclo de comunicación**: 250ms
- **Timeout**: 2000ms
- **Módulo requerido**: node-red-contrib-s7 v3.1.0

## Flujo de Datos

1. **Reconocimiento Facial**: App Flutter → `/plc` → PLC (variable usuario)
2. **Configuración Admin**: App Flutter → `/plc-params` → PLC (múltiples variables)
3. **Comandos Operador**: App Flutter → `/plc-operator` → PLC (marcha/paro)

## Debug y Monitoreo

El flow incluye nodos de debug para:
- Visualizar datos de reconocimiento facial
- Monitorear parámetros enviados al PLC
- Verificar comandos del operador

## Instalación y Configuración

1. Importar el archivo `Comunicacion3PNodeRed.json` en Node-RED
2. Verificar que el módulo `node-red-contrib-s7` esté instalado
3. Configurar la IP del PLC en el endpoint S7
4. Verificar conectividad de red con el PLC
5. Activar el flow

## Notas Importantes

- El PLC debe estar configurado con las direcciones de memoria especificadas
- La red debe permitir comunicación en el puerto 102
- Los valores se convierten automáticamente al tipo de dato requerido por el PLC
- El flow incluye logging para facilitar el debugging
