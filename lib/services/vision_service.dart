import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/component.dart';
import '../utils/component_data.dart';

class VisionService {
  static const String _apiKey = "AIzaSyCUUB2Q8hr0o7E-MquFZ-8XCy6KR-8VlmY";

  late GenerativeModel _geminiModel;

  VisionService() {
    _initGemini();
  }

  void _initGemini() {
    _geminiModel = GenerativeModel(
      model: 'models/gemini-1.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.2,
        topP: 0.95,
        topK: 40,
        maxOutputTokens: 1024,
      ),
    );
  }

  Future<ComponentModel?> identifyComponent(String imagePath) async {
    print("VisionService: Analyzing image at $imagePath");
    return _identifyWithGemini(imagePath);
  }

  Future<ComponentModel?> _identifyWithGemini(String imagePath) async {
    try {
      final bytes = await File(imagePath).readAsBytes();

      // Determine MIME type
      final ext = imagePath.split('.').last.toLowerCase();
      final mime = ext == 'png' ? 'image/png' : 'image/jpeg';

      final prompt = _buildPrompt();

      final content = [
        Content.multi([
          DataPart(mime, bytes),
          TextPart(prompt),
        ])
      ];

      print("VisionService: Sending to Gemini...");
      final response = await _geminiModel
          .generateContent(content)
          .timeout(const Duration(seconds: 30));

      if (response.text == null || response.text!.trim().isEmpty) {
        print("VisionService: Empty response from Gemini.");
        return _buildFallback("Unknown Component",
            "The AI could not process this image. Please try with better lighting.");
      }

      return _parseResponse(response.text!);
    } on TimeoutException {
      print("VisionService: Request timed out.");
      return _buildFallback("Connection Timeout",
          "Request timed out. Please check your internet and try again.");
    } catch (e) {
      print("VisionService ERROR: $e");
      return _buildFallback(
          "Analysis Error", "Error: ${e.toString().substring(0, e.toString().length.clamp(0, 100))}");
    }
  }

  String _buildPrompt() {
    final componentList =
        ComponentData.components.map((c) => '- id: "${c.id}", name: "${c.name}"').join('\n');

    return '''
You are an expert electronics engineer and educator helping students aged 12-18 identify electronic components.

Analyze the image carefully. Identify the electronic component shown.

Known components in our database:
$componentList

INSTRUCTIONS:
1. Look at the shape, color, labels, pins, markings, and size of the component.
2. If it matches one in the database list above, use that EXACT id and name.
3. If it does NOT match any in the list, still describe what you see with a new id (snake_case).
4. ALWAYS return a result — never say you cannot identify. Make your best assessment.
5. Be educational and beginner-friendly in your description.

Return ONLY a valid JSON object with NO extra text before or after:
{
  "id": "component_id",
  "name": "Full Component Name",
  "description": "Clear 1-2 sentence description of what this component is and does, beginner-friendly.",
  "voltage": "Operating voltage range (e.g., 5V, 3.3V-5V, Passive)",
  "applications": ["use case 1", "use case 2", "use case 3"],
  "pin_diagram": "Brief pin/connection info (e.g., VCC, GND, SIG pins)",
  "tips": "One useful beginner tip for using this component",
  "confidence": 0.95
}
''';
  }

  ComponentModel? _parseResponse(String rawText) {
    try {
      String text = rawText.trim();

      // Strip markdown code blocks if present
      if (text.contains('```json')) {
        text = text.split('```json')[1].split('```')[0].trim();
      } else if (text.contains('```')) {
        text = text.split('```')[1].split('```')[0].trim();
      }

      // Extract JSON object if there's extra text
      final jsonStart = text.indexOf('{');
      final jsonEnd = text.lastIndexOf('}');
      if (jsonStart >= 0 && jsonEnd > jsonStart) {
        text = text.substring(jsonStart, jsonEnd + 1);
      }

      final data = jsonDecode(text) as Map<String, dynamic>;

      final String id = (data['id'] ?? 'unknown_component').toString().trim();
      final String name = (data['name'] ?? 'Unknown Component').toString().trim();
      final String description = (data['description'] ?? 'AI-identified component.').toString().trim();
      final String voltage = (data['voltage'] ?? 'Unknown').toString().trim();
      final String pinDiagram = (data['pin_diagram'] ?? '').toString().trim();
      final String tips = (data['tips'] ?? '').toString().trim();

      final List<String> applications = data['applications'] is List
          ? List<String>.from(data['applications'])
          : [];

      // Try exact match in local database first
      final exactMatch = ComponentData.components.where((c) => c.id == id).firstOrNull;
      if (exactMatch != null) {
        print("VisionService: Exact DB match → ${exactMatch.name}");
        return exactMatch;
      }

      // Try fuzzy match (partial id or name)
      final fuzzyMatch = ComponentData.components.where((c) {
        final cIdLower = c.id.toLowerCase();
        final idLower = id.toLowerCase();
        final nameLower = name.toLowerCase();
        return cIdLower.contains(idLower) ||
            idLower.contains(cIdLower) ||
            c.name.toLowerCase().contains(nameLower) ||
            nameLower.contains(c.name.toLowerCase());
      }).firstOrNull;

      if (fuzzyMatch != null) {
        print("VisionService: Fuzzy DB match → ${fuzzyMatch.name}");
        return fuzzyMatch;
      }

      // Build a dynamic ComponentModel from Gemini's response
      print("VisionService: No DB match, building dynamic component → $name");
      return ComponentModel(
        id: id,
        name: name,
        description: description,
        voltage: voltage,
        applications: applications,
        keywords: [name],
        pinDiagram: pinDiagram.isNotEmpty ? pinDiagram : null,
        tutorial: tips.isNotEmpty ? tips : null,
      );
    } catch (e) {
      print("VisionService: JSON parse error: $e");
      print("VisionService: Raw response was: $rawText");

      // Last resort — try to extract name from raw text
      final nameMatch = RegExp(r'"name"\s*:\s*"([^"]+)"').firstMatch(rawText);
      final descMatch = RegExp(r'"description"\s*:\s*"([^"]+)"').firstMatch(rawText);

      final name = nameMatch?.group(1) ?? 'Electronic Component';
      final desc = descMatch?.group(1) ?? 'AI identified this as an electronic component.';

      return ComponentModel(
        id: 'ai_identified',
        name: name,
        description: desc,
        voltage: 'Unknown',
        applications: ['Electronics', 'Prototyping'],
        keywords: [name],
      );
    }
  }

  /// Always-available fallback — never returns null anymore
  ComponentModel _buildFallback(String name, String description) {
    return ComponentModel(
      id: 'scan_error',
      name: name,
      description: description,
      voltage: 'N/A',
      applications: [],
      keywords: [],
    );
  }
}