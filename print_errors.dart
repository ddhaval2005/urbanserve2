import 'dart:convert';
import 'dart:io';

void main() async {
  final result = await Process.run('dart', ['analyze', '--format=json']);
  
  final lines = result.stdout.toString().split('\n');
  String jsonStr = '';
  for (final line in lines) {
    if (line.trim().startsWith('{') && line.trim().endsWith('}')) {
      jsonStr = line.trim();
      break;
    }
  }

  if (jsonStr.isEmpty) return;

  final data = jsonDecode(jsonStr);
  final diagnostics = data['diagnostics'] as List;

  final outFile = File('errors_clean.txt');
  final outLines = [];
  for (final diag in diagnostics) {
    final severity = diag['severity'];
    if (severity != 'ERROR') continue;
    
    final path = diag['location']['file'];
    final line = diag['location']['range']['start']['line'];
    outLines.add('$path:$line');
  }
  outFile.writeAsStringSync(outLines.join('\n'));
}
