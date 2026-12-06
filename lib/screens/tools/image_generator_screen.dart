import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/tool_header_bar.dart';

class ImageGeneratorScreen extends StatefulWidget {
  const ImageGeneratorScreen({super.key});

  @override
  State<ImageGeneratorScreen> createState() => _ImageGeneratorScreenState();
}

class _ImageGeneratorScreenState extends State<ImageGeneratorScreen> {
  final TextEditingController _promptController = TextEditingController();
  String _aspectRatio = '1:1';
  String _quality = 'high';
  String _style = 'cinematic';
  String _selectedModel = 'openai-image-2.6';
  bool _isGenerating = false;
  bool _isSaving = false;
  bool _isSharing = false;
  String? _generatedImageUrl;
  final List<String> _recentImages = [];

  static const Map<String, ({String label, String size, double ratio})>
      _aspectOptions = {
    '1:1': (label: '1:1 (1024×1024)', size: '1024x1024', ratio: 1.0),
    '3:2': (
      label: '3:2 Landscape (1536×1024)',
      size: '1536x1024',
      ratio: 3 / 2,
    ),
    '2:3': (
      label: '2:3 Portrait (1024×1536)',
      size: '1024x1536',
      ratio: 2 / 3,
    ),
  };

  static const Map<String, ({String label, String enrichment})> _stylePresets = {
    'cinematic': (
      label: 'Cinematic',
      enrichment:
          'cinematic lighting, ultra-detailed, sharp focus, rich depth of field',
    ),
    'photorealistic': (
      label: 'Photorealistic',
      enrichment:
          'photorealistic, natural lighting, crisp textures, 35mm lens, high detail',
    ),
    'digital_art': (
      label: 'Digital Art',
      enrichment:
          'vibrant digital illustration, clean composition, intricate details, studio quality',
    ),
    'anime': (
      label: 'Anime',
      enrichment:
          'high-quality anime art style, expressive lighting, crisp shading, detailed background',
    ),
    'minimalist': (
      label: 'Minimalist',
      enrichment:
          'clean minimalist composition, balanced negative space, sharp edges, modern aesthetic',
    ),
    'none': (label: 'Natural', enrichment: ''),
  };

  static const List<({String id, String title, String subtitle})> _aiEngines = [
    (
      id: 'openai-image-2.6',
      title: 'OpenAI Image 2.6',
      subtitle: 'General HD',
    ),
    (
      id: 'axom-ai/axomai-visual-garima',
      title: 'Axom Visual Garima',
      subtitle: 'Assam Flux LoRA',
    ),
  ];

  static const List<String> _promptSuggestions = [
    'Traditional Bihu dancers in Assam tea garden at golden hour',
    'Majuli island satra architecture with serene Brahmaputra river',
    'One-horned rhinoceros in Kaziranga grassland foggy sunrise',
    'Futuristic Guwahati smart city with cybernetic flyovers and neon lights',
  ];

  static const List<String> _garimaSuggestions = [
    'Bihu Dance in Assam',
    'Kaziranga One-Horned Rhino',
    'Assam Tea Garden Sunrise',
    'Kamakhya Temple Architecture',
  ];

  bool get _isGarimaSelected =>
      _selectedModel == 'axom-ai/axomai-visual-garima';

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  String _buildEnrichedPrompt(String rawPrompt) {
    final parts = <String>[rawPrompt];
    if (_isGarimaSelected) {
      parts.add(
        'authentic Assamese cultural detail, traditional Assam aesthetic, rich heritage motifs',
      );
    }
    final enrichment = _stylePresets[_style]?.enrichment ?? '';
    if (enrichment.isNotEmpty) {
      parts.add(enrichment);
    }
    return parts.join(', ');
  }

  Future<void> _handleGenerate() async {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty) return;

    setState(() {
      _isGenerating = true;
      _generatedImageUrl = null;
    });

    final selectedAspect = _aspectOptions[_aspectRatio] ?? _aspectOptions['1:1']!;
    final result = await ApiService.generateImage(
      prompt: _buildEnrichedPrompt(prompt),
      style: _style,
      aspectRatio: _aspectRatio,
      size: selectedAspect.size,
      quality: _quality,
      model: _selectedModel,
    );

    if (!mounted) return;

    final imageUrl = result['image_url']?.toString();
    if (imageUrl != null && imageUrl.isNotEmpty) {
      setState(() {
        _isGenerating = false;
        _generatedImageUrl = imageUrl;
        _recentImages.remove(imageUrl);
        _recentImages.insert(0, imageUrl);
      });
    } else {
      setState(() {
        _isGenerating = false;
      });
      final errorMsg =
          result['error']?.toString() ?? 'Failed to generate image.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<File?> _downloadToTemp(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) return null;
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/axomai_image_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(response.bodyBytes);
    return file;
  }

  Future<void> _handleSave() async {
    final url = _generatedImageUrl;
    if (url == null || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      final file = await _downloadToTemp(url);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            file != null
                ? 'Saved image to ${file.path}'
                : 'Failed to download image.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Save failed: $e'),
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleShare() async {
    final url = _generatedImageUrl;
    if (url == null || _isSharing) return;
    setState(() => _isSharing = true);
    try {
      final file = await _downloadToTemp(url);
      if (file == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to download image for sharing.'),
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)]),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Share failed: $e'),
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  void _showFullScreenPreview(String imageUrl) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          fit: StackFit.expand,
          children: [
            InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Center(
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: SafeArea(
                child: IconButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.6),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const ToolHeaderBar(title: 'AI Image Generator'),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.bentoPageGradient,
        ),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // AI Engine Bento Selector
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AI Engine',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (int i = 0; i < _aiEngines.length; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(
                                () => _selectedModel = _aiEngines[i].id,
                              ),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: _selectedModel == _aiEngines[i].id
                                      ? AppTheme.accentPink.withValues(alpha: 0.08)
                                      : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _selectedModel == _aiEngines[i].id
                                        ? AppTheme.accentPink
                                        : AppTheme.borderColor,
                                    width: _selectedModel == _aiEngines[i].id
                                        ? 1.5
                                        : 1.0,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _aiEngines[i].title,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: _selectedModel == _aiEngines[i].id
                                            ? AppTheme.accentPink
                                            : const Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _aiEngines[i].subtitle,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Prompt Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Image Prompt',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _promptController,
                      maxLines: 3,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF0F172A),
                      ),
                      decoration: const InputDecoration(
                        hintText:
                            'Describe what you want to create in English or Assamese...',
                        hintStyle: TextStyle(
                          color: Color(0xFF475569),
                          fontSize: 13,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  const SizedBox(height: 10),
                  // Aspect ratio & size selector
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in _aspectOptions.entries)
                        _buildPill(
                          entry.value.label,
                          _aspectRatio == entry.key,
                          () => setState(() => _aspectRatio = entry.key),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Quality & Style selector
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildPill(
                        'HD (High)',
                        _quality == 'high',
                        () => setState(() => _quality = 'high'),
                        color: AppTheme.accentPink,
                      ),
                      _buildPill(
                        'Standard',
                        _quality == 'standard',
                        () => setState(() => _quality = 'standard'),
                        color: AppTheme.accentCyan,
                      ),
                      for (final entry in _stylePresets.entries)
                        _buildPill(
                          entry.value.label,
                          _style == entry.key,
                          () => setState(() => _style = entry.key),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Prompt Suggestions
            Text(
              _isGarimaSelected ? 'Assam Inspirations' : 'Suggestions',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: (_isGarimaSelected
                        ? _garimaSuggestions
                        : _promptSuggestions)
                    .map((suggestion) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ActionChip(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppTheme.borderColor),
                      ),
                      label: Text(
                        suggestion.length > 34
                            ? '${suggestion.substring(0, 34)}...'
                            : suggestion,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      onPressed: () {
                        _promptController.text = suggestion;
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),

            // Generate Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentPink,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _isGenerating ? null : _handleGenerate,
              child: _isGenerating
                  ? const SpinKitRing(
                      color: Colors.white, size: 18, lineWidth: 2)
                  : const Text(
                      'Generate Artwork',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
            ),

            const SizedBox(height: 24),

            // Result Display
            if (_generatedImageUrl != null) ...[
              GestureDetector(
                onTap: () => _showFullScreenPreview(_generatedImageUrl!),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: (_aspectOptions[_aspectRatio] ??
                            _aspectOptions['1:1']!)
                        .ratio,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          _generatedImageUrl!,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              decoration: const BoxDecoration(
                                gradient: AppTheme.bentoLightSurface2,
                              ),
                              alignment: Alignment.center,
                              child: const SpinKitDoubleBounce(
                                  color: AppTheme.accentPink, size: 30),
                            );
                          },
                        ),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.zoom_out_map_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.download_rounded,
                      label: _isSaving ? 'Saving...' : 'Save',
                      onTap: _isSaving ? null : _handleSave,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.share_rounded,
                      label: _isSharing ? 'Sharing...' : 'Share',
                      onTap: _isSharing ? null : _handleShare,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.refresh_rounded,
                      label: 'Regenerate',
                      onTap: _isGenerating ? null : _handleGenerate,
                    ),
                  ),
                ],
              ),
            ],
            if (_recentImages.length > 1) ...[
              const SizedBox(height: 18),
              const Text(
                'Recent Creations',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _recentImages.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final url = _recentImages[index];
                    final isSelected = url == _generatedImageUrl;
                    return GestureDetector(
                      onTap: () => setState(() => _generatedImageUrl = url),
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.accentPurple
                                : AppTheme.borderColor,
                            width: isSelected ? 2.5 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(url, fit: BoxFit.cover),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF6EE7B7),
                  width: 1.5,
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Note',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'AI image generation transforms your text prompt into original artwork using your chosen aspect ratio and quality mode.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: AppTheme.accentPurple),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPill(String label, bool isSelected, VoidCallback onTap,
      {Color color = AppTheme.accentPurple}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.14) : null,
          gradient: isSelected ? null : AppTheme.bentoLightSurface2,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : AppTheme.borderColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? color : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}
