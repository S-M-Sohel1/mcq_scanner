import 'dart:io';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:mcq_scanner_app/commons/constants/constants.dart';
import '../models/scan_models.dart';

class ScannerService {
  final ImagePicker _picker = ImagePicker();

  // TODO: Change this to your server IP for physical device testing
  // Example: 'http://192.168.1.100:8000'
  static const String baseUrl = Constants.baseUrl;

  Future<File?> pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      return File(image.path);
    }
    return null;
  }

  Future<ScanResult> analyzeImage(File image, int numQuestions) async {
    try {
      var uri = Uri.parse('$baseUrl/api/analyze-sheet');
      var request = http.MultipartRequest('POST', uri);

      // Add headers
      request.headers['Accept'] = 'application/json';

      // Add image file
      request.files.add(await http.MultipartFile.fromPath('image', image.path));

      // Send request with 3-minute timeout (API can take up to 3 minutes)
      var streamedResponse = await request.send().timeout(
        const Duration(minutes: 3),
        onTimeout: () {
          throw Exception('Request timeout after 3 minutes. Please try again.');
        },
      );
      var response = await http.Response.fromStream(streamedResponse);

      // Parse response
      if (response.statusCode == 200) {
        var jsonResponse = json.decode(response.body);

        if (jsonResponse['success'] == true) {
          Map<String, dynamic> data = jsonResponse['data'];

          // Convert API response to DetectedAnswer list
          List<DetectedAnswer> detectedAnswers = [];

          for (int i = 1; i <= numQuestions; i++) {
            String questionKey = i.toString();
            var answerValue = data[questionKey];

            if (answerValue == null) {
              // Null answer = wrong (no answer detected)
              detectedAnswers.add(
                DetectedAnswer(
                  answer: 'N/A',
                  hasError: true,
                  errorReason: 'No answer detected',
                ),
              );
            } else if (answerValue is List) {
              // Multiple answers = wrong
              detectedAnswers.add(
                DetectedAnswer(
                  answer: answerValue.join(', '),
                  hasError: true,
                  errorReason: 'Multiple answers detected',
                ),
              );
            } else {
              // Single answer = valid
              detectedAnswers.add(
                DetectedAnswer(answer: answerValue.toString(), hasError: false),
              );
            }
          }

          return ScanResult(
            detectedAnswers: detectedAnswers,
            timestamp: DateTime.now(),
            imagePath: image.path,
          );
        } else {
          throw Exception(
            jsonResponse['message'] ?? 'Unknown error from server',
          );
        }
      } else if (response.statusCode == 422) {
        var jsonResponse = json.decode(response.body);
        throw Exception(jsonResponse['message'] ?? 'Validation error');
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
