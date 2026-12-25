import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../core/locators/locator.dart';
import '../../../shared/themes/app_text_style.dart';

class TicketPhoto extends StatelessWidget {
  const TicketPhoto(
    this.photo, {
    super.key,
    required this.height,
    required this.label,
  });

  final String? photo;
  final double height;

  final String label;

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: height,
        width: double.infinity,
        color: ColorName.disabledBg,
        child: photo == null
            ? _message('Phiếu không kèm ảnh')
            : photo.startsWith('/')
            ? _RemotePhoto(photo, key: ValueKey(photo), label: label)
            : Image.file(
                photoService.file(photo),
                fit: BoxFit.cover,
                semanticLabel: label,
                errorBuilder: (_, _, _) => _message('Không mở được ảnh'),
              ),
      ),
    );
  }
}

Widget _message(String text) => Center(
  child: Padding(
    padding: const EdgeInsets.all(12),
    child: Text(text, textAlign: TextAlign.center, style: mutedStyle(14)),
  ),
);

class _RemotePhoto extends StatefulWidget {
  const _RemotePhoto(this.path, {super.key, required this.label});

  final String path;
  final String label;

  @override
  State<_RemotePhoto> createState() => _RemotePhotoState();
}

class _RemotePhotoState extends State<_RemotePhoto> {
  late final Future<Uint8List> _bytes = apiClient.bytes(widget.path);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _bytes,
      builder: (context, snapshot) {
        if (snapshot.hasError) return _message('Không mở được ảnh');
        final bytes = snapshot.data;
        if (bytes == null) return _message('Đang tải ảnh…');
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          semanticLabel: widget.label,
        );
      },
    );
  }
}

class PhotoBadge extends StatelessWidget {
  const PhotoBadge(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: ColorName.ink,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: ts(12, weight: FontWeight.w600, color: Colors.white),
      ),
    );
  }
}
