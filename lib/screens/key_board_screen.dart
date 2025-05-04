import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';


import '../services/keyboard_service.dart';
import '../widgets/bottom_nav_bar.dart';

class KeyboardBackgroundScreen extends StatefulWidget {
  const KeyboardBackgroundScreen({Key? key}) : super(key: key);

  @override
  _KeyboardBackgroundScreenState createState() => _KeyboardBackgroundScreenState();
}

class _KeyboardBackgroundScreenState extends State<KeyboardBackgroundScreen> {
  XFile? _selectedImage;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();

    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1920,
      );

      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      print('Error picking image: $e');
      Get.snackbar(
        'Error',
        'Failed to pick image: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _applyBackgroundImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await KeyboardService.setKeyboardBackgroundImage(_selectedImage!);
      Get.snackbar(
        'Success',
        'Background image applied to keyboard',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print('Error applying background image: $e');
      Get.snackbar(
        'Error',
        'Failed to apply background image: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _clearBackgroundImage() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await KeyboardService.clearKeyboardBackgroundImage();
      setState(() {
        _selectedImage = null;
      });
      Get.snackbar(
        'Success',
        'Background image removed from keyboard',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print('Error clearing background image: $e');
      Get.snackbar(
        'Error',
        'Failed to clear background image: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Keyboard Background'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Background Image',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: _selectedImage != null
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(_selectedImage!.path),
                  fit: BoxFit.cover,
                ),
              )
                  : Center(
                child: Icon(
                  Icons.image,
                  size: 64,
                  color: Colors.grey[400],
                ),
              ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _pickImage,
                    icon: Icon(Icons.photo_library),
                    label: Text('Select Image'),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isLoading || _selectedImage == null ? null : _clearBackgroundImage,
                    icon: Icon(Icons.delete),
                    label: Text('Clear Image'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 32),
            if (_selectedImage != null)
              ElevatedButton(
                onPressed: _isLoading ? null : _applyBackgroundImage,
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text('Apply Background Image'),
                ),
              ),
            SizedBox(height: 16),
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tips for Keyboard Background',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    ListTile(
                      leading: Icon(Icons.lightbulb_outline),
                      title: Text('Choose images with good contrast'),
                      subtitle: Text('Text should be readable on your background'),
                      contentPadding: EdgeInsets.zero,
                    ),
                    ListTile(
                      leading: Icon(Icons.photo_size_select_actual),
                      title: Text('Use appropriate image size'),
                      subtitle: Text('Large images may slow down keyboard performance'),
                      contentPadding: EdgeInsets.zero,
                    ),
                    ListTile(
                      leading: Icon(Icons.visibility),
                      title: Text('Test your keyboard after applying'),
                      subtitle: Text('Make sure keys are visible and usable'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      //bottomNavigationBar: BottomNavBar(currentIndex: 1),
    );
  }
}