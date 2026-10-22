import 'dart:io';

Future<List<int>> readFileBytes(String path) => File(path).readAsBytes();

Future<bool> localFileExists(String path) => File(path).exists();
