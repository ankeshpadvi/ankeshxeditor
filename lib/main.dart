import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/home/home_screen.dart';
import 'features/photo_editor/photo_editor_screen.dart';
import 'features/video_editor/video_editor_screen.dart';

void main() {
  runApp(const MyApp());
}

class AppProvider extends ChangeNotifier {
  String? _selectedImagePath;
  String? _selectedVideoPath;

  String? get selectedImagePath => _selectedImagePath;
  String? get selectedVideoPath => _selectedVideoPath;

  void setSelectedImagePath(String? path) {
    _selectedImagePath = path;
    notifyListeners();
  }

  void setSelectedVideoPath(String? path) {
    _selectedVideoPath = path;
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'AnkeshX Editor',
        theme: ThemeData(
          colorScheme: .fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/photo_editor': (context) => const PhotoEditorScreen(),
          '/video_editor': (context) => const VideoEditorScreen(),
        },
      ),
    );
  }
}
