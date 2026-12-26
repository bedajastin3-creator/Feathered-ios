import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/theme/feathered_colors.dart';
import '../state/app_controller.dart';
import 'animated_post_background.dart';
import 'feathered_avatar.dart';

class CreatePostModal extends StatefulWidget {
  final AppController controller;
  final String? initialMediaMode;

  const CreatePostModal({super.key, required this.controller, this.initialMediaMode});

  static Future<void> show(BuildContext context, AppController controller, {String? mode}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CreatePostModal(controller: controller, initialMediaMode: mode),
    );
  }

  @override
  State<CreatePostModal> createState() => _CreatePostModalState();
}

class _CreatePostModalState extends State<CreatePostModal> {
  final _textController = TextEditingController();
  final _picker = ImagePicker();
  File? _imageFile;
  File? _videoFile;
  String? _selectedBg;
  String? _feeling;
  String _visibility = 'public';
  bool _submitting = false;

  static const _feelings = ['Happy 😊', 'Blessed 🙏', 'Excited 🎉', 'Grateful ❤️', 'Motivated 🔥', 'Relaxed 😎'];

  @override
  void initState() {
    super.initState();
    if (widget.initialMediaMode == 'photo') {
      WidgetsBinding.instance.addPostFrameCallback((_) => _pickImage());
    } else if (widget.initialMediaMode == 'video') {
      WidgetsBinding.instance.addPostFrameCallback((_) => _pickVideo());
    }
  }

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (file != null && mounted) {
      setState(() {
        _imageFile = File(file.path);
        _videoFile = null;
        _selectedBg = null;
      });
    }
  }

  Future<void> _pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file != null && mounted) {
      setState(() {
        _videoFile = File(file.path);
        _imageFile = null;
        _selectedBg = null;
      });
    }
  }

  Future<void> _publish() async {
    final text = _textController.text.trim();
    if (text.isEmpty && _imageFile == null && _videoFile == null) return;
    setState(() => _submitting = true);
    final ok = await widget.controller.createPost(
      content: text,
      imageFile: _imageFile,
      videoFile: _videoFile,
      backgroundStyle: _selectedBg,
      feeling: _feeling,
      visibility: _visibility,
    );
    if (mounted) {
      setState(() => _submitting = false);
      if (ok) {
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not publish post. Please try again.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final user = widget.controller.currentUser;
    final bgs = AnimatedPostBackground.presetGradients.keys.toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Row(
                children: [
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                  const Expanded(
                    child: Text('Create Post', textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                  ElevatedButton(
                    onPressed: _submitting ? null : _publish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.primaryBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: _submitting
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Post', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: c.border),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  Row(
                    children: [
                      FeatheredAvatar(name: user.name, imageUrl: user.profileImageUrl, size: 44),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.textPrimary)),
                          Row(
                            children: [
                              DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _visibility,
                                  isDense: true,
                                  style: TextStyle(fontSize: 12, color: c.textSecondary, fontWeight: FontWeight.w600),
                                  items: const [
                                    DropdownMenuItem(value: 'public', child: Text('Public')),
                                    DropdownMenuItem(value: 'followers', child: Text('Followers')),
                                    DropdownMenuItem(value: 'private', child: Text('Only me')),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) setState(() => _visibility = v);
                                  },
                                ),
                              ),
                              if (_feeling != null) ...[
                                const SizedBox(width: 8),
                                Text('• $_feeling', style: TextStyle(fontSize: 12, color: c.accentBlue)),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _textController,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      hintText: "What's on your mind?",
                      border: InputBorder.none,
                      filled: false,
                    ),
                    style: TextStyle(fontSize: 17, color: c.textPrimary),
                  ),
                  if (_imageFile != null)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.file(_imageFile!, width: double.infinity, fit: BoxFit.cover),
                        ),
                        Positioned(
                          right: 8,
                          top: 8,
                          child: CircleAvatar(
                            backgroundColor: Colors.black54,
                            child: IconButton(
                              icon: const Icon(Icons.close_rounded, color: Colors.white),
                              onPressed: () => setState(() => _imageFile = null),
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (_videoFile != null)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: c.bgCardElevated, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Icon(Icons.videocam_rounded, color: c.primaryBlue),
                          const SizedBox(width: 10),
                          Expanded(child: Text('Video ready to upload', style: TextStyle(color: c.textPrimary))),
                          IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => setState(() => _videoFile = null)),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  if (_imageFile == null && _videoFile == null) ...[
                    Text('Backgrounds', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.textSecondary)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          GestureDetector(
                            onTap: () => setState(() => _selectedBg = null),
                            child: Container(
                              width: 36,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: _selectedBg == null ? c.primaryBlue : c.borderStrong, width: 2),
                              ),
                              child: const Icon(Icons.block_rounded, size: 16),
                            ),
                          ),
                          ...bgs.map((k) {
                            final colors = AnimatedPostBackground.presetGradients[k]!;
                            final active = _selectedBg == k;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedBg = k),
                              child: Container(
                                width: 36,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: LinearGradient(colors: colors),
                                  border: active ? Border.all(color: Colors.white, width: 2.5) : null,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _feelings
                        .map((f) => ChoiceChip(
                              label: Text(f),
                              selected: _feeling == f,
                              onSelected: (sel) => setState(() => _feeling = sel ? f : null),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: c.border),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    TextButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.photo_library_rounded, color: Color(0xFF10B981)),
                      label: const Text('Photo'),
                    ),
                    TextButton.icon(
                      onPressed: _pickVideo,
                      icon: const Icon(Icons.videocam_rounded, color: Color(0xFFEF4444)),
                      label: const Text('Video'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
