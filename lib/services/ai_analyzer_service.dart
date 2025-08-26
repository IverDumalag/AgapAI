import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AiAnalyzerService {
     Future<Map<String, dynamic>> sendToaiService({
          required String audioFilePath,
          required String summaryText,
     }) async {
          final uri = Uri.parse('${dotenv.env['AI_API_URL']}/assess');
          print('[AiAnalyzerService] Sending to API:');
          print('URL: $uri');
          print('SummaryText: $summaryText');
          print('AudioFilePath: $audioFilePath');
          final request = http.MultipartRequest('POST', uri)
               ..fields['topic'] = summaryText
               ..files.add(await http.MultipartFile.fromPath('user_audio', audioFilePath));

          print('[AiAnalyzerService] Request fields: ${request.fields}');
          print('[AiAnalyzerService] Request files: ${request.files.map((f) => f.filename).toList()}');

          final response = await request.send();
          print('[AiAnalyzerService] Response status: ${response.statusCode}');
          final respStr = await response.stream.bytesToString();
          print('[AiAnalyzerService] Response body: $respStr');
          if (response.statusCode == 200) {
               print('[AiAnalyzerService] Connected to API successfully (status 200)');
               // You may want to parse JSON here
               return {'status': 'success', 'data': respStr};
          } else {
               print('[AiAnalyzerService] API connection failed (status ${response.statusCode})');
               return {'status': 'error', 'code': response.statusCode, 'body': respStr};
          }
     }
}