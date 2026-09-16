import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../services/ai/gemini_service.dart';
import '../controllers/ai_doctor_controller.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input.dart';
import '../widgets/disclaimer.dart';
import '../widgets/typing_indicator.dart';

class AiDoctorScreen extends StatefulWidget {
  const AiDoctorScreen({super.key});

  @override
  State<AiDoctorScreen> createState() => _AiDoctorScreenState();
}

class _AiDoctorScreenState extends State<AiDoctorScreen> {
  late AiDoctorController _controller;

  final ScrollController _scrollController =
  ScrollController();

  // ============================================================
  // QUICK ACTIONS
  // ============================================================

  static const List<Map<String, dynamic>> _quickActions = [
    {
      'icon': Icons.calendar_month_rounded,
      'label': 'Đặt lịch khám',
    },
    {
      'icon': Icons.search_rounded,
      'label': 'Tìm bác sĩ',
    },
    {
      'icon': Icons.assignment_rounded,
      'label': 'Tra kết quả',
    },
  ];

  // ============================================================
  // INIT
  // ============================================================
  // chạy đúng 1 lần khi widget được tạo ra, trước khi vẽ giao diện lần đầu
  @override
  void initState() {
    super.initState();

    final apiKey =
        dotenv.env['GEMINI_API_KEY'] ?? '';

    _controller = AiDoctorController(
      geminiService: GeminiService(
        apiKey: apiKey,
      ),
    );
  }

  // ============================================================
  // SCROLL
  // ============================================================

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(
            milliseconds: 300,
          ),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ============================================================
  // DISPOSE
  // ============================================================
  // chạy khi widget bị hủy, dùng để giải phóng tài nguyên
  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================
  // chạy mỗi khi giao diện cần vẽ lại, trả về cây widget
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // ----------------------------------------------------
          // QUICK ACTIONS
          // ----------------------------------------------------
          _buildQuickActions(),
          // ----------------------------------------------------
          // CHAT
          // ----------------------------------------------------
          Expanded(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, child) {
                return ListView.builder(
                  controller: _scrollController,

                  physics:
                  const AlwaysScrollableScrollPhysics(),

                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior
                      .onDrag,

                  padding: const EdgeInsets.only(
                    top: 8,
                    bottom: 12,
                  ),

                  itemCount:
                  _controller.messages.length +
                      (_controller.isTyping ? 1 : 0),

                  itemBuilder: (context, index) {
                    // ------------------------------------------------
                    // TYPING INDICATOR
                    // ------------------------------------------------

                    if (_controller.isTyping &&
                        index ==
                            _controller.messages.length) {
                      return const TypingIndicator();
                    }

                    // ------------------------------------------------
                    // CHAT MESSAGE
                    // ------------------------------------------------

                    return ChatBubble(
                      message:
                      _controller.messages[index],
                    );
                  },
                );
              },
            ),
          ),

          // ----------------------------------------------------
          // DISCLAIMER
          // ----------------------------------------------------

          const Disclaimer(),

          // ----------------------------------------------------
          // INPUT
          // ----------------------------------------------------

          ChatInput(
            controller:
            _controller.textController,

            onSend: () {
              final text =
                  _controller.textController.text;

              if (text.trim().isEmpty) {
                return;
              }

              _controller.sendMessage(text);

              _scrollToBottom();
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // APP BAR
  // ============================================================

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor:
      AppColors.primaryDark,

      foregroundColor: Colors.white,

      elevation: 0,

      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 20,
        ),
        onPressed: () {
          Navigator.of(context).maybePop();
        },
      ),

      title: Row(
        children: [
          // ----------------------------------------------------
          // HOSPITAL ICON
          // ----------------------------------------------------

          Container(
            width: 40,
            height: 40,

            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.25,
              ),
              shape: BoxShape.circle,

              border: Border.all(
                color: Colors.white54,
                width: 1.5,
              ),
            ),

            child: const Icon(
              Icons.local_hospital_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),

          const SizedBox(width: 10),

          // ----------------------------------------------------
          // TITLE
          // ----------------------------------------------------

          const Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [
              Text(
                'Trợ lý AI',

                style: TextStyle(
                  fontSize: 15,
                  fontWeight:
                  FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),

              Text(
                'Bệnh viện Bạch Mai',

                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.white70,
                  fontWeight:
                  FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),

      actions: [
        IconButton(
          icon: const Icon(
            Icons.more_vert_rounded,
            size: 22,
          ),
          onPressed: () {
            _showOptionsMenu(context);
          },
        ),
      ],
    );
  }

  // ============================================================
  // QUICK ACTIONS
  // ============================================================

  Widget _buildQuickActions() {
    return Container(
      color: Colors.white,

      padding:
      const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),

      child: Row(
        children:
        _quickActions.map(
              (action) {
            return Expanded(
              child: Padding(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 3,
                ),

                child: _QuickActionChip(
                  icon:
                  action['icon'] as IconData,

                  label:
                  action['label'] as String,

                  onTap: () {
                    _handleQuickAction(
                      action['label'] as String,
                    );
                  },
                ),
              ),
            );
          },
        ).toList(),
      ),
    );
  }

  // ============================================================
  // QUICK ACTION HANDLER
  // ============================================================

  void _handleQuickAction(
      String label,
      ) {
    _controller.sendMessage(label);

    _scrollToBottom();
  }

  // ============================================================
  // OPTIONS MENU
  // ============================================================

  void _showOptionsMenu(
      BuildContext context,
      ) {
    showModalBottomSheet(
      context: context,

      shape:
      const RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),

      builder: (_) {
        return Padding(
          padding:
          const EdgeInsets.symmetric(
            vertical: 16,
          ),

          child: Column(
            mainAxisSize:
            MainAxisSize.min,

            children: [
              // ------------------------------------------------
              // DELETE CHAT
              // ------------------------------------------------

              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.redAccent,
                ),

                title: const Text(
                  'Xóa lịch sử trò chuyện',
                ),

                onTap: () {
                  Navigator.pop(context);

                  _controller
                      .clearMessages();
                },
              ),

              // ------------------------------------------------
              // ABOUT
              // ------------------------------------------------

              ListTile(
                leading: const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primaryDark,
                ),

                title: const Text(
                  'Về Trợ lý AI',
                ),

                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

// ================================================================
// QUICK ACTION CHIP
// ================================================================

class _QuickActionChip
    extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(
      BuildContext context,
      ) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        padding:
        const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 7,
        ),

        decoration:
        BoxDecoration(
          color:
          AppColors.primaryLight,

          borderRadius:
          BorderRadius.circular(20),

          border: Border.all(
            color:
            AppColors.primary,

            width: 1,
          ),
        ),

        child: Row(
          mainAxisAlignment:
          MainAxisAlignment.center,

          mainAxisSize:
          MainAxisSize.min,

          children: [
            Icon(
              icon,
              size: 14,
              color:
              AppColors.primaryDark,
            ),

            const SizedBox(width: 4),

            Flexible(
              child: Text(
                label,

                style: const TextStyle(
                  fontSize: 11.5,
                  color:
                  AppColors.primaryDark,
                  fontWeight:
                  FontWeight.w600,
                ),

                overflow:
                TextOverflow.ellipsis,

                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}