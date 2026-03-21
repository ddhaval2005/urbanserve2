import 'dart:convert';
import 'dart:io';

void main() async {
  print('Running dart analyze...');
  final result = await Process.run('dart', ['analyze', '--format=json']);
  
  if (result.stdout.toString().isEmpty) {
    print('No analysis output found.');
    return;
  }
  
  // The first line might not be json if there are warnings, but usually we can find the json block.
  final lines = result.stdout.toString().split('\n');
  String jsonStr = '';
  for (final line in lines) {
    if (line.trim().startsWith('{') && line.trim().endsWith('}')) {
      jsonStr = line.trim();
      break;
    }
  }

  if (jsonStr.isEmpty) {
    print('Could not find JSON output in dart analyze.');
    print(result.stdout);
    return;
  }

  final data = jsonDecode(jsonStr);
  final diagnostics = data['diagnostics'] as List;
  
  print('Found ${diagnostics.length} issues.');

  final Map<String, List<int>> fileToLines = {};

  for (final diag in diagnostics) {
    final severity = diag['severity'];
    if (severity != 'ERROR') continue;
    final path = diag['location']['file'];
    final line = diag['location']['range']['start']['line'];
    print('$path:$line');
  }
}

  int filesModified = 0;
  int constsRemoved = 0;

  for (final entry in fileToLines.entries) {
    final path = entry.key;
    final linesToRemove = entry.value.toSet(); // unique lines
    
    final file = File(path);
    if (!file.existsSync()) continue;
    
    final fileLines = file.readAsLinesSync();
    bool modified = false;
    
    for (final lineIndex in linesToRemove) {
      if (lineIndex - 1 >= 0 && lineIndex - 1 < fileLines.length) {
        
        bool found = false;
        // Search backwards up to 5 lines to find the 'const ' keyword
        for (int offset = 0; offset < 5; offset++) {
          int targetLine = (lineIndex - 1) - offset;
          if (targetLine < 0) break;
          
          final original = fileLines[targetLine];
          if (original.contains('const ')) {
            // Replace the LAST occurrence or FIRST? Just replace 'const '
            fileLines[targetLine] = original.replaceFirst('const ', '');
            modified = true;
            constsRemoved++;
            found = true;
            break;
          }
        }
      }
    }
    
    if (modified) {
      file.writeAsStringSync(fileLines.join('\n'));
      filesModified++;
    }
  }
  
  print('Removed \$constsRemoved const keywords across \$filesModified files.');
}
