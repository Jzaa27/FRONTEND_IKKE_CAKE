
import 'dart:io';
import 'package:flutter/material.dart';
import '../services/image_service.dart';

class ImagePickerWidget extends StatefulWidget {
  final File? image;
  final Function(File?) onImageSelected;

  const ImagePickerWidget({
    super.key,
    this.image,
    required this.onImageSelected,
  });

  @override
  State<ImagePickerWidget> createState() =>
      _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
  Future<void> pickImage(bool fromCamera) async {
    final File? image = fromCamera
        ? await ImageService.pickFromCamera()
        : await ImageService.pickFromGallery();

    if (image != null) {
      widget.onImageSelected(image);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 180,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: widget.image != null
              ? Image.file(
                  widget.image!,
                  fit: BoxFit.cover,
                )
              : const Icon(
                  Icons.image,
                  size: 65,
                  color: Colors.grey,
                ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => pickImage(false),
                icon: const Icon(Icons.photo_library),
                label: const Text('Galeri'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => pickImage(true),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Kamera'),
              ),
            ),
          ],
        ),

        if (widget.image != null)
          TextButton.icon(
            onPressed: () {
              widget.onImageSelected(null);
            },
            icon: const Icon(Icons.delete),
            label: const Text('Hapus Foto'),
          ),
      ],
    );
  }
}
