import 'dart:io';
import 'package:flutter/material.dart';

/// A reusable circular profile avatar with fallback logic:
/// 1. Locally picked file (edit mode)          -> shown first
/// 2. Existing network image (already saved)   -> shown if no local file
/// 3. Placeholder icon                          -> shown if neither is available
///    OR if the network image fails to load.
///
/// Usage in edit mode:
/// ```dart
/// ProfileAvatar(
///   radius: 45,
///   localFile: _profileImage,        // File? picked via image_picker
///   networkImageUrl: existing?.profileImage,
///   onTap: _pickImage,               // tap to change photo in edit mode
///   showEditBadge: true,             // shows a small camera/edit icon overlay
/// )
/// ```
class ProfileAvatar extends StatefulWidget {
  const ProfileAvatar({
    super.key,
    this.radius = 45,
    this.localFile,
    this.networkImageUrl,
    this.onTap,
    this.showEditBadge = false,
    this.backgroundColor = const Color(0xFFE2E8F0),
    this.iconColor = const Color(0xFF94A3B8),
  });

  final double radius;

  /// A locally picked file (e.g. from image_picker), takes priority over [networkImageUrl].
  final File? localFile;

  /// URL of an already-uploaded profile image.
  final String? networkImageUrl;

  /// Optional tap handler — typically used in edit mode to trigger image picking.
  final VoidCallback? onTap;

  /// Whether to show a small edit/camera badge in the corner (edit mode UX).
  final bool showEditBadge;

  final Color backgroundColor;
  final Color iconColor;

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  // Tracks whether the network image failed to load, so we can fall back
  // to the placeholder icon instead of showing a blank circle.
  bool _networkImageFailed = false;

  @override
  void didUpdateWidget(covariant ProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset the failure flag if the URL or local file actually changed,
    // so a previously-failed URL gets a fresh chance to load if swapped.
    if (oldWidget.networkImageUrl != widget.networkImageUrl ||
        oldWidget.localFile != widget.localFile) {
      _networkImageFailed = false;
    }
  }

  bool get _hasLocalFile => widget.localFile != null;

  bool get _hasNetworkImage =>
      !_hasLocalFile &&
      widget.networkImageUrl != null &&
      widget.networkImageUrl!.isNotEmpty &&
      !_networkImageFailed;

  ImageProvider? get _backgroundImage {
    if (_hasLocalFile) return FileImage(widget.localFile!);
    if (_hasNetworkImage) return NetworkImage(widget.networkImageUrl!);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final avatar = CircleAvatar(
      radius: widget.radius,
      backgroundColor: widget.backgroundColor,
      backgroundImage: _backgroundImage,
      onBackgroundImageError: _hasNetworkImage
          ? (exception, stackTrace) {
              // Triggers a rebuild showing the placeholder icon instead
              // of a blank circle when the network image fails.
              if (mounted) {
                setState(() => _networkImageFailed = true);
              }
            }
          : null,
      child: _backgroundImage == null
          ? Icon(
              Icons.person_outline_rounded,
              size:
                  widget.radius *
                  0.89, // keeps proportion to old size=40/radius=45
              color: widget.iconColor,
            )
          : null,
    );

    final content = widget.showEditBadge
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              avatar,
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          )
        : avatar;

    if (widget.onTap == null) return content;

    return GestureDetector(onTap: widget.onTap, child: content);
  }
}
