import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../services/voice_service.dart';
import '../theme/app_theme.dart';

class InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;
  final bool webSearch;
  final bool isAssameseTranslit;
  final VoidCallback onToggleWebSearch;
  final VoidCallback onToggleTranslit;
  final VoidCallback onOpenTools;
  final VoidCallback onPickAttachment;
  final VoidCallback onSend;
  final double? bottomPadding;
  final String languageLabel;
  final ValueChanged<String>? onLanguageChanged;
  final bool listening;
  final bool hasAttachment;
  final bool transcribing;
  final VoidCallback? onMic;
  final bool isAuthenticated;

  const InputBar({
    super.key,
    this.languageLabel = 'অসমীয়া',
    this.onLanguageChanged,
    this.listening = false,
    this.hasAttachment = false,
    this.transcribing = false,
    this.onMic,
    this.isAuthenticated = false,
    required this.controller,
    required this.isLoading,
    required this.webSearch,
    this.isAssameseTranslit = false,
    required this.onToggleWebSearch,
    required this.onToggleTranslit,
    required this.onOpenTools,
    required this.onPickAttachment,
    required this.onSend,
    this.bottomPadding,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final effectiveBottom = isKeyboardOpen
        ? (safeBottom + 8)
        : ((bottomPadding ?? 8) + safeBottom);

    final barBg = isDark ? AppTheme.bgMain : Colors.white;
    final barBorder = isDark ? AppTheme.borderColor : const Color(0xFFE2E8F0);
    final cardBg = isDark ? AppTheme.bgInput : const Color(0xFFF8FAFC);
    final cardBorder = isDark ? AppTheme.borderColor : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? AppTheme.textPrimary : const Color(0xFF0F172A);
    final textSecondary = isDark
        ? AppTheme.textSecondary
        : const Color(0xFF475569);
    final textMuted = isDark ? AppTheme.textMuted : const Color(0xFF94A3B8);
    final pillBg = isDark ? AppTheme.bgPill : const Color(0xFFF1F5F9);
    final pillBorder = isDark ? AppTheme.borderColor : const Color(0xFFE2E8F0);

    return Container(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 6,
        bottom: effectiveBottom,
      ),
      decoration: BoxDecoration(
        color: barBg.withValues(alpha: 0.95),
        border: Border(top: BorderSide(color: barBorder, width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Single Unified ChatGPT-Style Input Card
          Container(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isAssameseTranslit
                    ? AppTheme.accentEmerald.withValues(alpha: 0.5)
                    : cardBorder,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // 1. ChatGPT-Style Plus (+) Action Dropdown (Upload, Web Search, Tools)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: _buildPlusActionDropdown(
                    context,
                    isDark,
                    textPrimary,
                    textMuted,
                    cardBorder,
                  ),
                ),
                const SizedBox(width: 8),

                // 2. Expandable Message Input Field
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 36,
                      maxHeight: 120,
                    ),
                    child: TextField(
                      controller: controller,
                      maxLines: 4,
                      minLines: 1,
                      textInputAction: TextInputAction.newline,
                      style: TextStyle(color: textPrimary, fontSize: 14.5),
                      decoration: InputDecoration(
                        hintText: listening
                            ? 'Listening... speak now...'
                            : transcribing
                            ? 'Writing down what you said...'
                            : isAssameseTranslit
                            ? 'অসমীয়াত লিখক (e.g. axom)...'
                            : 'Message Axom AI...',
                        hintStyle: TextStyle(
                          color: listening ? Colors.redAccent : textMuted,
                          fontSize: 14.5,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),

                // 3. Voice Typing Microphone Button
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: ValueListenableBuilder<double>(
                    valueListenable: VoiceService.instance.level,
                    builder: (context, lv, child) => Container(
                      width: 34,
                      height: 34,
                      foregroundDecoration: listening
                          ? BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.redAccent.withValues(
                                  alpha: 0.35 + 0.4 * lv,
                                ),
                                width: 1 + 4 * lv,
                              ),
                            )
                          : null,
                      decoration: BoxDecoration(
                        color: listening
                            ? Colors.redAccent.withValues(alpha: 0.2)
                            : pillBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: listening ? Colors.redAccent : pillBorder,
                        ),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: transcribing
                            ? SpinKitRing(
                                color: textSecondary,
                                size: 16,
                                lineWidth: 2,
                              )
                            : Icon(
                                listening
                                    ? Icons.stop_rounded
                                    : Icons.mic_rounded,
                                size: 18,
                                color: listening
                                    ? Colors.redAccent
                                    : textSecondary,
                              ),
                        onPressed: (isLoading || transcribing) ? null : onMic,
                        tooltip: listening ? 'Stop' : 'Voice typing',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // 4. Send Message Button
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, child) {
                      final canSend =
                          (value.text.trim().isNotEmpty || hasAttachment) &&
                          !isLoading;

                      return Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          gradient: canSend
                              ? AppTheme.primaryGradient
                              : LinearGradient(
                                  colors: [
                                    Colors.white.withValues(alpha: 0.08),
                                    Colors.white.withValues(alpha: 0.04),
                                  ],
                                ),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: isLoading
                              ? const SpinKitRing(
                                  color: Colors.white,
                                  size: 16,
                                  lineWidth: 2,
                                )
                              : Icon(
                                  Icons.arrow_upward_rounded,
                                  size: 18,
                                  color: canSend
                                      ? Colors.white
                                      : AppTheme.textDim,
                                ),
                          onPressed: canSend ? onSend : null,
                          tooltip: 'Send message',
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Bottom Disclaimer
          const Padding(
            padding: EdgeInsets.only(top: 6.0),
            child: Text(
              'Axom AI can make mistakes. Please verify important information.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5, color: AppTheme.textDim),
            ),
          ),
        ],
      ),
    );
  }

  // ─── CHATGPT-STYLE PLUS (+) DROPDOWN MENU ───────────────────────────────
  Widget _buildPlusActionDropdown(
    BuildContext context,
    bool isDark,
    Color textPrimary,
    Color textMuted,
    Color borderColor,
  ) {
    return InkWell(
      onTap: () => _showBentoActionsSheet(context),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          gradient: AppTheme.bentoLightSurface1,
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFFA7F3D0),
            width: 1,
          ),
        ),
        child: const Center(
          child: Icon(
            Icons.add_rounded,
            color: Color(0xFF059669),
            size: 20,
          ),
        ),
      ),
    );
  }

  void _showBentoActionsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.of(ctx).padding.bottom + 18,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: AppTheme.borderColor),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildBentoSheetCard(
                    icon: Icons.file_upload_outlined,
                    title: 'Upload',
                    subtitle: isAuthenticated ? 'Image or PDF' : 'Login required',
                    useFirstGradient: true,
                    accentColor: const Color(0xFF10B981),
                    isDisabled: !isAuthenticated,
                    onTap: () {
                      Navigator.pop(ctx);
                      onPickAttachment();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildBentoSheetCard(
                    icon: Icons.language_rounded,
                    title: 'Web Search',
                    subtitle: !isAuthenticated
                        ? 'Login required'
                        : (webSearch ? 'Active' : 'Off'),
                    badge: isAuthenticated && webSearch ? 'ON' : null,
                    useFirstGradient: false,
                    accentColor: const Color(0xFF06B6D4),
                    isDisabled: !isAuthenticated,
                    onTap: () {
                      Navigator.pop(ctx);
                      onToggleWebSearch();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildBentoSheetCard(
                    icon: Icons.grid_view_rounded,
                    title: 'AI Tools Hub',
                    subtitle: 'PDF, Voice & Media',
                    useFirstGradient: false,
                    accentColor: const Color(0xFF6366F1),
                    onTap: () {
                      Navigator.pop(ctx);
                      onOpenTools();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBentoSheetCard({
    required IconData icon,
    required String title,
    required String subtitle,
    String? badge,
    required bool useFirstGradient,
    required Color accentColor,
    bool isDisabled = false,
    required VoidCallback onTap,
  }) {
    const disabledSurface = Color(0xFFF1F5F9);
    const disabledBorder = Color(0xFFCBD5E1);
    const disabledForeground = Color(0xFF94A3B8);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDisabled ? disabledSurface : null,
            gradient: isDisabled
                ? null
                : (useFirstGradient
                    ? AppTheme.bentoLightSurface1
                    : AppTheme.bentoLightSurface2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDisabled
                  ? disabledBorder
                  : (useFirstGradient
                      ? const Color(0xFFA7F3D0)
                      : const Color(0xFFC7D2FE)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isDisabled ? const Color(0xFFE2E8F0) : null,
                      gradient: isDisabled
                          ? null
                          : LinearGradient(
                              colors: [
                                accentColor,
                                accentColor.withValues(alpha: 0.78),
                              ],
                            ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      icon,
                      color: isDisabled ? disabledForeground : Colors.white,
                      size: 19,
                    ),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: isDisabled ? disabledForeground : AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color:
                      isDisabled ? disabledForeground : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
