import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceService {
  final double threshold;
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.accurate,
      enableLandmarks: true,
      enableClassification: true,
      enableTracking: true,
      minFaceSize: 0.15,
    ),
  );
  
  Map<String, List<double>> _embeddings = {};
  
  FaceService({double? threshold}) : threshold = threshold ?? 0.3; // Threshold más permisivo

  Future<void> loadModel() async {
    await loadStoredEmbeddings();
    print('FaceService: Cargados ${_embeddings.length} embeddings');
    for (String name in _embeddings.keys) {
      print('FaceService: Usuario registrado: $name');
    }
  }

  Future<void> loadStoredEmbeddings() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    
    for (String key in keys) {
      if (key.startsWith('embedding_')) {
        final embeddingString = prefs.getString(key);
        if (embeddingString != null) {
          final embedding = embeddingString
              .split(',')
              .map((e) => double.parse(e))
              .toList();
          final name = key.replaceFirst('embedding_', '');
          _embeddings[name] = embedding;
          print('FaceService: Cargado embedding para $name (${embedding.length} características)');
        }
      }
    }
  }

  Future<void> saveEmbedding(String name, List<double> embedding) async {
    _embeddings[name] = embedding;
    final prefs = await SharedPreferences.getInstance();
    final embeddingString = embedding.join(',');
    await prefs.setString('embedding_$name', embeddingString);
    print('FaceService: Guardado embedding para $name (${embedding.length} características)');
  }

  List<double> _extractFeatures(img.Image image) {
    // Enfoque mejorado: más características para mejor precisión
    final resized = img.copyResize(image, width: 32, height: 32);
    final features = <double>[];
    
    // Características globales (5 características)
    double totalLuminance = 0, totalR = 0, totalG = 0, totalB = 0;
    double minLuminance = 1.0, maxLuminance = 0.0;
    int pixelCount = 0;
    
    for (int y = 0; y < 32; y++) {
      for (int x = 0; x < 32; x++) {
        final pixel = resized.getPixel(x, y);
        final luminance = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b) / 255.0;
        totalLuminance += luminance;
        totalR += pixel.r / 255.0;
        totalG += pixel.g / 255.0;
        totalB += pixel.b / 255.0;
        if (luminance < minLuminance) minLuminance = luminance;
        if (luminance > maxLuminance) maxLuminance = luminance;
        pixelCount++;
      }
    }
    
    final avgLuminance = totalLuminance / pixelCount;
    final avgR = totalR / pixelCount;
    final avgG = totalG / pixelCount;
    final avgB = totalB / pixelCount;
    final contrast = maxLuminance - minLuminance;
    
    features.addAll([avgLuminance, avgR, avgG, avgB, contrast]);
    
    // Características regionales (16 características)
    // Dividir imagen en 4x4 regiones y calcular luminosidad promedio de cada región
    for (int regionY = 0; regionY < 4; regionY++) {
      for (int regionX = 0; regionX < 4; regionX++) {
        double regionLuminance = 0;
        int regionPixelCount = 0;
        
        for (int y = regionY * 8; y < (regionY + 1) * 8; y++) {
          for (int x = regionX * 8; x < (regionX + 1) * 8; x++) {
            final pixel = resized.getPixel(x, y);
            final luminance = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b) / 255.0;
            regionLuminance += luminance;
            regionPixelCount++;
          }
        }
        
        features.add(regionLuminance / regionPixelCount);
      }
    }
    
    // Características de gradiente (8 características)
    // Calcular gradientes horizontales y verticales en el centro
    for (int y = 12; y < 20; y += 2) {
      for (int x = 12; x < 20; x += 2) {
        if (x < 31 && y < 31) {
          final pixel1 = resized.getPixel(x, y);
          final pixel2 = resized.getPixel(x + 1, y);
          final pixel3 = resized.getPixel(x, y + 1);
          
          final luminance1 = (0.299 * pixel1.r + 0.587 * pixel1.g + 0.114 * pixel1.b) / 255.0;
          final luminance2 = (0.299 * pixel2.r + 0.587 * pixel2.g + 0.114 * pixel2.b) / 255.0;
          final luminance3 = (0.299 * pixel3.r + 0.587 * pixel3.g + 0.114 * pixel3.b) / 255.0;
          
          final gradX = (luminance2 - luminance1).abs();
          final gradY = (luminance3 - luminance1).abs();
          
          features.add(gradX);
          features.add(gradY);
        }
      }
    }
    
    // Características de textura (4 características)
    // Calcular varianza de luminosidad en diferentes regiones
    final regions = [
      [0, 0, 16, 16],    // Esquina superior izquierda
      [16, 0, 32, 16],   // Esquina superior derecha
      [0, 16, 16, 32],   // Esquina inferior izquierda
      [16, 16, 32, 32],  // Esquina inferior derecha
    ];
    
    for (final region in regions) {
      double sum = 0, sumSq = 0;
      int count = 0;
      
      for (int y = region[1]; y < region[3]; y++) {
        for (int x = region[0]; x < region[2]; x++) {
          final pixel = resized.getPixel(x, y);
          final luminance = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b) / 255.0;
          sum += luminance;
          sumSq += luminance * luminance;
          count++;
        }
      }
      
      final mean = sum / count;
      final variance = (sumSq / count) - (mean * mean);
      features.add(variance);
    }
    
    print('FaceService: Extraídas ${features.length} características mejoradas');
    print('FaceService: Luminosidad: ${avgLuminance.toStringAsFixed(3)}, R: ${avgR.toStringAsFixed(3)}, G: ${avgG.toStringAsFixed(3)}, B: ${avgB.toStringAsFixed(3)}, Contraste: ${contrast.toStringAsFixed(3)}');
    
    return features;
  }

  Future<List<double>> getEmbedding(img.Image image) async {
    final features = _extractFeatures(image);
    return features;
  }

  Future<String?> recognizeFace(img.Image image) async {
    if (_embeddings.isEmpty) {
      print('FaceService: No hay embeddings registrados');
      return null;
    }

    try {
      final embedding = await getEmbedding(image);
      print('FaceService: Reconociendo rostro con ${embedding.length} características');
      
      String? bestMatch;
      double bestDistance = double.infinity;
      String? secondBestMatch;
      double secondBestDistance = double.infinity;

      // Calcular distancias para todos los usuarios registrados
      Map<String, double> distances = {};
      for (String name in _embeddings.keys) {
        final distance = _calculateDistance(embedding, _embeddings[name]!);
        distances[name] = distance;
        print('FaceService: Distancia para $name: $distance');
        
        if (distance < bestDistance) {
          secondBestDistance = bestDistance;
          secondBestMatch = bestMatch;
          bestDistance = distance;
          bestMatch = name;
        } else if (distance < secondBestDistance) {
          secondBestDistance = distance;
          secondBestMatch = name;
        }
      }

      // Threshold adaptativo mucho más permisivo
      final adaptiveThreshold = threshold * (embedding.length / 5.0) * 10.0; // Ajuste muy permisivo para 57 características
      print('FaceService: Threshold base: $threshold, Adaptativo: $adaptiveThreshold');
      
      // Verificar si la mejor distancia está dentro del threshold
      if (bestMatch != null && bestDistance < adaptiveThreshold) {
        // Verificar que hay suficiente diferencia entre el mejor y segundo mejor match
        final distanceDifference = secondBestDistance - bestDistance;
        final minDifference = adaptiveThreshold * 0.15; // 15% del threshold como diferencia mínima (menos estricto)
        
        if (distanceDifference > minDifference) {
          print('FaceService: ✅ Rostro reconocido como $bestMatch (distancia: $bestDistance, threshold: $adaptiveThreshold)');
          print('FaceService: Diferencia con segundo mejor: $distanceDifference (mínimo requerido: $minDifference)');
          return bestMatch;
        } else {
          print('FaceService: ⚠️ Diferencia insuficiente entre matches. Mejor: $bestMatch ($bestDistance), Segundo: $secondBestMatch ($secondBestDistance)');
          print('FaceService: Diferencia: $distanceDifference, Mínimo requerido: $minDifference');
          return null;
        }
      } else {
        print('FaceService: ❌ Rostro no reconocido. Mejor distancia: $bestDistance para $bestMatch (threshold: $adaptiveThreshold)');
        return null;
      }

    } catch (e) {
      print('FaceService: Error reconociendo rostro: $e');
      return null;
    }
  }

  double _calculateDistance(List<double> embedding1, List<double> embedding2) {
    if (embedding1.length != embedding2.length) {
      throw Exception('Embedding dimensions do not match: ${embedding1.length} vs ${embedding2.length}');
    }

    // Distancia Manhattan (más simple que euclidiana)
    double sum = 0;
    for (int i = 0; i < embedding1.length; i++) {
      sum += (embedding1[i] - embedding2[i]).abs();
    }
    return sum;
  }

  Future<void> registerFace(String name, img.Image image) async {
    try {
      final embedding = await getEmbedding(image);
      await saveEmbedding(name, embedding);
      print('FaceService: ✅ Rostro registrado exitosamente para $name');
    } catch (e) {
      print('FaceService: Error registrando rostro: $e');
      rethrow;
    }
  }

  Map<String, List<double>> get embeddings => _embeddings;
  
  // Función para obtener información de debug
  String getDebugInfo() {
    String info = 'FaceService Debug Info:\n';
    info += 'Threshold: $threshold\n';
    info += 'Embeddings registrados: ${_embeddings.length}\n';
    for (String name in _embeddings.keys) {
      info += '- $name: ${_embeddings[name]!.length} características\n';
    }
    return info;
  }
  
  Future<void> clearAllEmbeddings() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    
    for (String key in keys) {
      if (key.startsWith('embedding_')) {
        await prefs.remove(key);
      }
    }
    
    _embeddings.clear();
    print('FaceService: ✅ Todos los embeddings han sido eliminados');
  }
  
  void dispose() {
    _faceDetector.close();
  }
}


