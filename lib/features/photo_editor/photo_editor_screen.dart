import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image/image.dart' as img;
import 'package:photo_view/photo_view.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../main.dart';

class PhotoEditorScreen extends StatefulWidget {
  const PhotoEditorScreen({super.key});

  @override
  State<PhotoEditorScreen> createState() => _PhotoEditorScreenState();
}

class _PhotoEditorScreenState extends State<PhotoEditorScreen> {
  double _brightness = 0;
  double _contrast = 0;
  double _saturation = 0;
  double _blur = 0;
  Color _overlayColor = Colors.transparent;
  String? _editedImagePath;

  @override
  void initState() {
    super.initState();
    final imagePath = context.read<AppProvider>().selectedImagePath;
    if (imagePath != null) {
      _editedImagePath = imagePath;
    }
  }

  Future<void> _applyFilters() async {
    final imagePath = context.read<AppProvider>().selectedImagePath;
    if (imagePath == null) return;

    try {
      final originalImage = img.decodeImage(await File(imagePath).readAsBytes());
      if (originalImage == null) return;

      var editedImage = originalImage;

      // Apply brightness
      if (_brightness != 0) {
        editedImage = img.adjustColor(editedImage, brightness: _brightness);
      }

      // Apply contrast
      if (_contrast != 0) {
        editedImage = img.adjustColor(editedImage, contrast: _contrast);
      }

      // Apply saturation
      if (_saturation != 0) {
        editedImage = img.adjustColor(editedImage, saturation: _saturation);
      }

      // Apply blur
      if (_blur > 0) {
        editedImage = img.gaussianBlur(editedImage, radius: _blur.toInt());
      }

      // Apply color overlay
      if (_overlayColor != Colors.transparent) {
        final overlay = img.Image(
          width: editedImage.width,
          height: editedImage.height,
        );
        for (var y = 0; y < editedImage.height; y++) {
          for (var x = 0; x < editedImage.width; x++) {
            final pixel = editedImage.getPixel(x, y);
            final r = (pixel.r + (_overlayColor.r * 255.0).round() * 0.2).clamp(0, 255).toInt();
            final g = (pixel.g + (_overlayColor.g * 255.0).round() * 0.2).clamp(0, 255).toInt();
            final b = (pixel.b + (_overlayColor.b * 255.0).round() * 0.2).clamp(0, 255).toInt();
            overlay.setPixelRgba(x, y, r, g, b, pixel.a);
          }
        }
        editedImage = overlay;
      }

      // Save edited image
      final tempDir = await getTemporaryDirectory();
      final savedPath = path.join(
        tempDir.path,
        'edited_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await File(savedPath).writeAsBytes(img.encodeJpg(editedImage, quality: 95));

      setState(() {
        _editedImagePath = savedPath;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error applying filters: $e')),
        );
      }
    }
  }

  Future<void> _saveImage() async {
    if (_editedImagePath == null) return;

    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'edited_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = path.join(directory.path, fileName);
      await File(_editedImagePath!).copy(savedPath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image saved to $savedPath')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving image: $e')),
        );
      }
    }
  }

  void _resetFilters() {
    setState(() {
      _brightness = 0;
      _contrast = 0;
      _saturation = 0;
      _blur = 0;
      _overlayColor = Colors.transparent;
      final imagePath = context.read<AppProvider>().selectedImagePath;
      _editedImagePath = imagePath;
    });
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = context.read<AppProvider>().selectedImagePath;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo Editor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetFilters,
            tooltip: 'Reset',
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveImage,
            tooltip: 'Save',
          ),
        ],
      ),
      body: imagePath == null
          ? const Center(child: Text('No image selected'))
          : Column(
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    color: Colors.black,
                    child: Center(
                      child: _editedImagePath != null
                          ? PhotoView(
                              imageProvider: FileImage(File(_editedImagePath!)),
                              minScale: PhotoViewComputedScale.contained,
                              maxScale: PhotoViewComputedScale.covered * 2,
                            )
                          : const CircularProgressIndicator(),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSlider(
                            label: 'Brightness',
                            value: _brightness,
                            min: -100,
                            max: 100,
                            onChanged: (value) {
                              setState(() => _brightness = value);
                            },
                          ),
                          _buildSlider(
                            label: 'Contrast',
                            value: _contrast,
                            min: -100,
                            max: 100,
                            onChanged: (value) {
                              setState(() => _contrast = value);
                            },
                          ),
                          _buildSlider(
                            label: 'Saturation',
                            value: _saturation,
                            min: -100,
                            max: 100,
                            onChanged: (value) {
                              setState(() => _saturation = value);
                            },
                          ),
                          _buildSlider(
                            label: 'Blur',
                            value: _blur,
                            min: 0,
                            max: 10,
                            onChanged: (value) {
                              setState(() => _blur = value);
                            },
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Color Overlay',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: _overlayColor,
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    _showColorPicker();
                                  },
                                  child: const Text('Pick Color'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _applyFilters,
                              icon: const Icon(Icons.auto_fix_high),
                              label: const Text('Apply Filters'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(value.toStringAsFixed(0)),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pick a color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: _overlayColor,
            onColorChanged: (color) {
              setState(() => _overlayColor = color);
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}
