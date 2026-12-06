import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'tools/voice_notes_generator_screen.dart';
import 'tools/word_to_pdf_screen.dart';
import 'tools/pdf_to_word_screen.dart';
import 'tools/image_to_pdf_screen.dart';
import 'tools/pdf_to_image_screen.dart';
import 'tools/image_format_converter_screen.dart';
import 'tools/compress_pdf_screen.dart';
import 'tools/image_compressor_screen.dart';
import 'tools/video_compressor_screen.dart';
import 'tools/image_generator_screen.dart';

class ToolsHubScreen extends StatelessWidget {
  final bool isRootTab;
  const ToolsHubScreen({super.key, this.isRootTab = false});

  void _openVoiceNotes(BuildContext context, {String mode = 'study'}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VoiceNotesGeneratorScreen(initialMode: mode),
      ),
    );
  }

  void _openWordToPdf(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WordToPdfScreen()),
    );
  }

  void _openPdfToWord(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PdfToWordScreen()),
    );
  }

  void _openImageToPdf(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ImageToPdfScreen()),
    );
  }

  void _openPdfToJpg(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PdfToImageScreen(initialFormat: 'jpg'),
      ),
    );
  }

  void _openPdfToPng(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PdfToImageScreen(initialFormat: 'png'),
      ),
    );
  }

  void _openImageFormatConverter(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ImageFormatConverterScreen(),
      ),
    );
  }

  void _openCompressPdf(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CompressPdfScreen()),
    );
  }

  void _openImageCompressor(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ImageCompressorScreen()),
    );
  }

  void _openVideoCompressor(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const VideoCompressorScreen()),
    );
  }

  void _openImageGenerator(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ImageGeneratorScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final borderCol = AppTheme.borderColor;
    final textPrimary = AppTheme.textPrimary;
    final textSecondary = AppTheme.textSecondary;

    final tools = <_ToolCardData>[
      _ToolCardData(
        title: 'Voice Notes',
        subtitle: 'Speech to notes',
        badge: 'PRO',
        icon: Icons.keyboard_voice_rounded,
        color: const Color(0xFF10B981),
        onTap: () => _openVoiceNotes(context),
      ),
      _ToolCardData(
        title: 'Word to PDF',
        subtitle: 'DOCX & DOC to PDF',
        badge: 'HD PDF',
        icon: Icons.picture_as_pdf_rounded,
        color: const Color(0xFF6366F1),
        onTap: () => _openWordToPdf(context),
      ),
      _ToolCardData(
        title: 'PDF to Word',
        subtitle: 'Editable .DOCX',
        badge: 'DOCX',
        icon: Icons.description_rounded,
        color: const Color(0xFF2563EB),
        onTap: () => _openPdfToWord(context),
      ),
      _ToolCardData(
        title: 'Image to PDF',
        subtitle: 'Photos to single PDF',
        badge: 'BATCH',
        icon: Icons.photo_library_rounded,
        color: const Color(0xFF8B5CF6),
        onTap: () => _openImageToPdf(context),
      ),
      _ToolCardData(
        title: 'Compress PDF',
        subtitle: 'Reduce size up to 90%',
        badge: 'OPTIMIZE',
        icon: Icons.compress_rounded,
        color: const Color(0xFFEC4899),
        onTap: () => _openCompressPdf(context),
      ),
      _ToolCardData(
        title: 'PDF to JPG',
        subtitle: 'Pages as HD images',
        badge: 'HIGH-RES',
        icon: Icons.collections_rounded,
        color: const Color(0xFFF97316),
        onTap: () => _openPdfToJpg(context),
      ),
      _ToolCardData(
        title: 'PDF to PNG',
        subtitle: 'Lossless PNG export',
        badge: 'LOSSLESS',
        icon: Icons.image_outlined,
        color: const Color(0xFF06B6D4),
        onTap: () => _openPdfToPng(context),
      ),
      _ToolCardData(
        title: 'Image Converter',
        subtitle: 'JPG, PNG, WebP & more',
        badge: 'UNIVERSAL',
        icon: Icons.transform_rounded,
        color: const Color(0xFF14B8A6),
        onTap: () => _openImageFormatConverter(context),
      ),
      _ToolCardData(
        title: 'Image Compressor',
        subtitle: 'Smart size reducer',
        badge: 'SMART',
        icon: Icons.photo_size_select_small_rounded,
        color: const Color(0xFFF59E0B),
        onTap: () => _openImageCompressor(context),
      ),
      _ToolCardData(
        title: 'Video Compressor',
        subtitle: 'Fast H.264 compress',
        badge: 'FFMPEG',
        icon: Icons.movie_creation_rounded,
        color: const Color(0xFF4F46E5),
        onTap: () => _openVideoCompressor(context),
      ),
      _ToolCardData(
        title: 'Image Generate',
        subtitle: 'AI art & visuals',
        badge: 'AI',
        icon: Icons.auto_awesome_rounded,
        color: const Color(0xFFEC4899),
        onTap: () => _openImageGenerator(context),
      ),
    ];

    return Scaffold(
      backgroundColor: AppTheme.bgMain,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            border: Border(
              bottom: BorderSide(color: borderCol, width: 0.5),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  if (!isRootTab) ...[
                    IconButton(
                      icon: Icon(Icons.arrow_back_rounded,
                          color: textPrimary, size: 22),
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 36, minHeight: 36),
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Back',
                    ),
                    const SizedBox(width: 8),
                  ],
                  // Same Axom AI + Assam AI Pill as HeaderBar
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderCol),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Axom AI',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Assam AI',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.bentoPageGradient,
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 2-Column Bento Grid (No Section Headers)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tools.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.08,
                ),
                itemBuilder: (context, index) {
                  final tool = tools[index];
                  final useFirstGradient = index.isEven;
                  return _buildBentoToolCard(
                    tool: tool,
                    useFirstGradient: useFirstGradient,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBentoToolCard({
    required _ToolCardData tool,
    required bool useFirstGradient,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final surfaceGradient = useFirstGradient
        ? AppTheme.bentoLightSurface1
        : AppTheme.bentoLightSurface2;
    final borderCol = useFirstGradient
        ? const Color(0xFFA7F3D0)
        : const Color(0xFFC7D2FE);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: tool.onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: surfaceGradient,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderCol, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top Row: Icon Box + Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          tool.color,
                          tool.color.withValues(alpha: 0.78),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: [
                        BoxShadow(
                          color: tool.color.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      tool.icon,
                      color: Colors.white,
                      size: 21,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: tool.color.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      tool.badge,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: tool.color,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),

              // Bottom: Title + Subtitle
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tool.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    tool.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolCardData {
  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ToolCardData({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
