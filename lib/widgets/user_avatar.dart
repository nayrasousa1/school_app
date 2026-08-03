import 'dart:convert';
import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final String name;
  final String? photoBase64;
  final double size;
  final double borderWidth;
  final Color borderColor;
  final IconData? editIcon;
  final VoidCallback? onTap;

  const UserAvatar({
    super.key,
    required this.name,
    this.photoBase64,
    this.size = 80,
    this.borderWidth = 2,
    this.borderColor = Colors.white,
    this.editIcon,
    this.onTap,
  });

  String get _initials {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts.first.isEmpty) return '?';

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? image;

    if (photoBase64 != null && photoBase64!.isNotEmpty) {
      try {
        image = MemoryImage(base64Decode(photoBase64!));
      } catch (_) {}
    }

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.all(borderWidth),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: borderColor,
                width: borderWidth,
              ),
            ),
            child: CircleAvatar(
              radius: size / 2,
              backgroundColor: Colors.blueGrey.shade300,
              backgroundImage: image,
              child: image == null
                  ? Text(
                      _initials,
                      style: TextStyle(
                        fontSize: size * 0.35,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
          ),
          if (editIcon != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  editIcon,
                  color: Colors.white,
                  size: size * 0.18,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
