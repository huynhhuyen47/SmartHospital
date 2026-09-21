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

    // Auto-scroll khi controller notify (AI reply xong hoặc typing indicator xuất hiện)
    _controller.addListener(_scrollToBottom);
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
    _controller.removeListener(_scrollToBottom);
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
      backgroundColor: AppColors.primary,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false, // Ẩn nút back — đây là tab chính
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.medical_services, color: Colors.white, size: 22),
          SizedBox(width: 8),
          Text(
            'Trợ lý AI',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert_rounded, size: 22, color: Colors.white),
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
    const questions = {
      'Đặt lịch khám': 'Tôi muốn đặt lịch khám thì cần làm gì và bệnh viện có những khoa nào?',
      'Tìm bác sĩ': 'Bệnh viện có những bác sĩ nào?',
      'Tra kết quả': 'Tôi muốn tra cứu kết quả khám thì làm thế nào?',
    };
    _controller.sendMessage(questions[label] ?? label);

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