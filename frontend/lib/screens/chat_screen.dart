import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';


import '../services/chat_service.dart';
import '../services/module_service.dart';
import '../state/providers.dart';
import '../theme/app_colors.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/glass_helpers.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, this.moduleId});

  final String? moduleId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      text: 'How can I help with this module today?',
      isUser: false,
    ),
  ];
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final isExpanded = ref.watch(chatModuleExpandedProvider);
    // Module name resolved from provider; falls back to moduleId while loading
    final userId = ref.watch(userIdProvider);
    final modulesAsync = userId != null
        ? ref.watch(modulesProvider(userId))
        : const AsyncValue<List<ApiModule>>.data([]);
    final module = modulesAsync.when(
      data: (mods) => mods.where((m) => m.id == widget.moduleId).isNotEmpty
          ? mods.firstWhere((m) => m.id == widget.moduleId)
          : (mods.isNotEmpty ? mods.first : null),
      loading: () => null,
      error: (_, __) => null,
    );
    final selectedSubtopic = ref.watch(selectedSubtopicProvider);
    final hasText = _controller.text.trim().isNotEmpty && !_isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Chat about Module',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: Column(
        children: [
          if (widget.moduleId != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: GestureDetector(
                onTap: () => ref.read(chatModuleExpandedProvider.notifier).state =
                    !isExpanded,
                child: FrostedGlass(
                  shape: const StadiumBorder(),
                  tintColor: AppColors.cardBg.withValues(alpha: 0.6),
                  borderColor: AppColors.accent.withValues(alpha: 0.4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: AppColors.cardBg,
                      border: Border.all(
                        color: AppColors.accent.withOpacity(0.4),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            module?.name ?? widget.moduleId ?? '',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 17,
                                ),
                          ),
                        ),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.textLight.withValues(alpha: 0.12),
                            ),
                            child: const Icon(
                              Icons.expand_more,
                              color: AppColors.textLight,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (widget.moduleId != null)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: isExpanded ? 130 : 0,
              padding: const EdgeInsets.only(left: 36, top: 8),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final subtopic in ref.watch(lecturesProvider(widget.moduleId!)).when(
                          data: (ls) => ls.map((l) => l.name).toList(),
                          loading: () => <String>[],
                          error: (_, __) => <String>[],
                        ))
                      GestureDetector(
                        onTap: () =>
                            ref.read(selectedSubtopicProvider.notifier).state =
                                subtopic,
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 4, right: 20),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: selectedSubtopic == subtopic
                                ? AppColors.accent.withOpacity(0.2)
                                : Colors.transparent,
                            border: Border.all(
                              color: selectedSubtopic == subtopic
                                  ? AppColors.accent.withOpacity(0.4)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            '-> $subtopic',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontSize: 13,
                                  color: AppColors.textLight,
                                ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  // Typing indicator
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: _TypingIndicator(),
                  );
                }
                final msg = _messages[index];
                return Align(
                  alignment: msg.isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: msg.isUser ? AppColors.accent : AppColors.cardBg,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(msg.isUser ? 18 : 4),
                        bottomRight: Radius.circular(msg.isUser ? 4 : 18),
                      ),
                      border: msg.isUser
                          ? null
                          : Border.all(
                              color: AppColors.accent.withOpacity(0.15),
                            ),
                    ),
                    child: Text(
                      msg.text,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        color: AppColors.textLight,
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.accent.withOpacity(0.2)),
              ),
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              12 + MediaQuery.of(context).padding.bottom,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.cardBg,
                    border: Border.all(
                      color: AppColors.accent.withOpacity(0.2),
                    ),
                  ),
                  child: const Icon(Icons.mic_none, color: AppColors.accent),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.accent.withOpacity(0.2),
                      ),
                    ),
                    child: TextField(
                      controller: _controller,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Ask about this module...',
                        hintStyle: TextStyle(
                          color: AppColors.textLight.withOpacity(0.4),
                        ),
                        border: InputBorder.none,
                      ),
                      style: const TextStyle(color: AppColors.textLight),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: hasText ? _handleSend : null,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: hasText ? AppGradients.primary : null,
                      color: hasText ? null : AppColors.cardBg,
                      border: Border.all(
                        color: AppColors.accent.withOpacity(0.2),
                      ),
                    ),
                    child: Icon(
                      Icons.send,
                      color: hasText
                          ? AppColors.textLight
                          : AppColors.textLight.withOpacity(0.4),
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: FlashBottomNav(location: location),
    );
  }

  Future<void> _handleSend() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;
    final moduleId = widget.moduleId;
    if (moduleId == null) {
      setState(() {
        _messages.add(const _ChatMessage(
          text: 'Please open a chat from a specific module to ask questions.',
          isUser: false,
        ));
      });
      return;
    }

    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _controller.clear();
      _isLoading = true;
    });

    try {
      final reply = await ChatService.send(moduleId, text);
      setState(() {
        _isLoading = false;
        _messages.add(_ChatMessage(text: reply, isUser: false));
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
        _messages.add(const _ChatMessage(
          text: 'Sorry, something went wrong. Please try again.',
          isUser: false,
        ));
      });
    }
  }
}

class _ChatMessage {
  const _ChatMessage({required this.text, required this.isUser});

  final String text;
  final bool isUser;
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomRight: Radius.circular(18),
          bottomLeft: Radius.circular(4),
        ),
        border: Border.all(color: AppColors.accent.withOpacity(0.15)),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final delay = i / 3;
              final opacity = ((_controller.value - delay).abs() < 0.5)
                  ? 0.3 + 0.7 * (1 - ((_controller.value - delay).abs() / 0.5))
                  : 0.3;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Opacity(
                  opacity: opacity.clamp(0.3, 1.0),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
