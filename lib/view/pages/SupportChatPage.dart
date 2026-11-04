import 'package:dozzax/l10n/app_localizations.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupportChatPage extends StatefulWidget {
  final String? initialMessage;
  final String? initialCustomerUid;

  const SupportChatPage({
    super.key,
    this.initialMessage,
    this.initialCustomerUid,
  });

  @override
  State<SupportChatPage> createState() => _SupportChatPageState();
}

class _SupportChatPageState extends State<SupportChatPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _supabase = Supabase.instance.client;

  User? _user;
  bool _isAdmin = false;
  bool _isLoadingAccess = true;
  bool _isSending = false;
  String? _accessError;
  String? _selectedCustomerUid;
  String? _selectedCustomerName;
  Stream<List<Map<String, dynamic>>>? _conversationsStream;
  Stream<List<Map<String, dynamic>>>? _messagesStream;

  @override
  void initState() {
    super.initState();
    _messageController.text = widget.initialMessage ?? '';
    _messageController.selection = TextSelection.collapsed(
      offset: _messageController.text.length,
    );
    _user = _supabase.auth.currentUser;
    if (_user == null) {
      _isLoadingAccess = false;
      return;
    }

    _messagesStream = _createMessagesStream(_user!.id);
    _loadAccess();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Stream<List<Map<String, dynamic>>> _createMessagesStream(String customerUid) {
    return _supabase
        .from('support_messages')
        .stream(primaryKey: ['id'])
        .eq('customer_uid', customerUid)
        .order('created_at');
  }

  Future<void> _loadAccess() async {
    final user = _user;
    if (user == null) return;

    try {
      final profile = await _supabase
          .from('programmer')
          .select('admin')
          .eq('uid', user.id)
          .maybeSingle();
      if (!mounted) return;

      final isAdmin = profile?['admin'] == true;
      setState(() {
        _isAdmin = isAdmin;
        _isLoadingAccess = false;
        _accessError = null;
        if (isAdmin) {
          _selectedCustomerUid = widget.initialCustomerUid;
          _messagesStream = widget.initialCustomerUid == null
              ? null
              : _createMessagesStream(widget.initialCustomerUid!);
          _conversationsStream = _supabase
              .from('support_conversations')
              .stream(primaryKey: ['customer_uid'])
              .order('updated_at', ascending: false);
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingAccess = false;
        _accessError = error.toString();
      });
    }
  }

  void _selectConversation(Map<String, dynamic> conversation) {
    final customerUid = conversation['customer_uid'].toString();
    setState(() {
      _selectedCustomerUid = customerUid;
      _selectedCustomerName = _conversationName(conversation);
      _messagesStream = _createMessagesStream(customerUid);
    });
  }

  Future<void> _sendMessage() async {
    final user = _user;
    final message = _messageController.text.trim();
    if (user == null || message.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    try {
      if (!_isAdmin) {
        final metadata = user.userMetadata ?? const <String, dynamic>{};
        final customerName =
            (metadata['full_name'] ??
                    metadata['name'] ??
                    metadata['display_name'] ??
                    '')
                .toString()
                .trim();
        await _supabase.from('support_conversations').upsert({
          'customer_uid': user.id,
          'customer_name': customerName,
          'customer_email': user.email ?? '',
        }, onConflict: 'customer_uid');
      }

      await _supabase.from('support_messages').insert({
        'customer_uid': _isAdmin ? _selectedCustomerUid : user.id,
        'sender_uid': user.id,
        'sender_is_admin': _isAdmin,
        'body': message,
      });
      _messageController.clear();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${AppLocalizations.of(context).chatSendError}: $error',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(
        title: Text(
          localizations.contactUs,
          style: GoogleFonts.lexend(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.surface(context),
        actions: [
          if (_user != null)
            IconButton(
              tooltip: localizations.refresh,
              onPressed: _isLoadingAccess ? null : _loadAccess,
              icon: const Icon(Icons.refresh, color: AppColors.primary),
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.pageGradient(context)),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final localizations = AppLocalizations.of(context);
    if (_user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline,
                color: AppColors.primary,
                size: 52,
              ),
              const SizedBox(height: 16),
              Text(
                localizations.chatSignInRequired,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.text(context), fontSize: 16),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/login'),
                icon: const Icon(Icons.login),
                label: Text(localizations.login),
              ),
            ],
          ),
        ),
      );
    }

    if (_isLoadingAccess) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_accessError != null) {
      return _buildError(
        '${localizations.chatLoadError}: $_accessError',
        _loadAccess,
      );
    }

    if (!_isAdmin) {
      return _buildChatPanel(
        customerUid: _user!.id,
        customerName: localizations.contactUs,
      );
    }

    return _buildAdminInbox();
  }

  Widget _buildAdminInbox() {
    final localizations = AppLocalizations.of(context);
    final stream = _conversationsStream;
    if (stream == null) {
      return _buildError(localizations.chatLoadError, _loadAccess);
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildError(
            '${localizations.chatLoadError}: ${snapshot.error}',
            _loadAccess,
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final conversations = snapshot.data ?? const <Map<String, dynamic>>[];
        if (_selectedCustomerUid == null && conversations.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _selectedCustomerUid == null) {
              _selectConversation(conversations.first);
            }
          });
        }

        Map<String, dynamic>? selectedConversation;
        for (final conversation in conversations) {
          if (conversation['customer_uid'] == _selectedCustomerUid) {
            selectedConversation = conversation;
            break;
          }
        }
        final width = MediaQuery.sizeOf(context).width;
        final isNarrow = width < 760;
        if (isNarrow) {
          if (selectedConversation != null) {
            return _buildChatPanel(
              customerUid: _selectedCustomerUid!,
              customerName:
                  _selectedCustomerName ??
                  _conversationName(selectedConversation),
              onBack: () => setState(() {
                _selectedCustomerUid = null;
                _selectedCustomerName = null;
                _messagesStream = null;
              }),
            );
          }
          return _buildConversationList(conversations);
        }

        return Row(
          children: [
            SizedBox(width: 310, child: _buildConversationList(conversations)),
            VerticalDivider(
              width: 1,
              color: AppColors.secondaryText(context).withValues(alpha: 0.2),
            ),
            Expanded(
              child: selectedConversation == null
                  ? Center(
                      child: Text(
                        localizations.chatSelectConversation,
                        style: TextStyle(
                          color: AppColors.secondaryText(context),
                        ),
                      ),
                    )
                  : _buildChatPanel(
                      customerUid: _selectedCustomerUid!,
                      customerName:
                          _selectedCustomerName ??
                          _conversationName(selectedConversation),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildConversationList(List<Map<String, dynamic>> conversations) {
    final localizations = AppLocalizations.of(context);
    if (conversations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            localizations.chatNoConversations,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.secondaryText(context)),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: conversations.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final conversation = conversations[index];
        final uid = conversation['customer_uid'].toString();
        final isSelected = uid == _selectedCustomerUid;
        return ListTile(
          selected: isSelected,
          selectedTileColor: AppColors.primary.withValues(alpha: 0.12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          leading: const CircleAvatar(
            backgroundColor: AppColors.primary,
            child: Icon(Icons.person_outline, color: Colors.white),
          ),
          title: Text(
            _conversationName(conversation),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.text(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            conversation['customer_email']?.toString() ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.secondaryText(context)),
          ),
          onTap: () => _selectConversation(conversation),
        );
      },
    );
  }

  String _conversationName(Map<String, dynamic> conversation) {
    final name = conversation['customer_name']?.toString().trim() ?? '';
    if (name.isNotEmpty) return name;
    final email = conversation['customer_email']?.toString().trim() ?? '';
    if (email.isNotEmpty) return email;
    return conversation['customer_uid']?.toString() ??
        AppLocalizations.of(context).customer;
  }

  Widget _buildChatPanel({
    required String customerUid,
    required String customerName,
    VoidCallback? onBack,
  }) {
    final localizations = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.all(14),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: (isDark ? AppColors.darkBorder : AppColors.lightBorder)
              .withValues(alpha: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              border: Border(
                bottom: BorderSide(
                  color: (isDark ? AppColors.darkBorder : AppColors.lightBorder)
                      .withValues(alpha: 0.7),
                ),
              ),
            ),
            child: Row(
              children: [
                if (onBack != null) ...[
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 4),
                ],
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.support_agent_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isAdmin ? customerName : localizations.contactUs,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.text(context),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _isAdmin
                            ? customerUid
                            : (Localizations.localeOf(context).languageCode ==
                                      'ar'
                                  ? 'فريق دعم Dozzax'
                                  : 'Dozzax support team'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.secondaryText(context),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ColoredBox(
              color: isDark ? AppColors.darkBg : AppColors.lightBg,
              child: _buildMessages(customerUid),
            ),
          ),
          _buildMessageComposer(),
        ],
      ),
    );
  }

  Widget _buildMessages(String customerUid) {
    final localizations = AppLocalizations.of(context);
    final stream = _messagesStream;
    if (stream == null) {
      return Center(
        child: Text(
          localizations.chatSelectConversation,
          style: TextStyle(color: AppColors.secondaryText(context)),
        ),
      );
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      key: ValueKey(customerUid),
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                '${localizations.chatLoadError}: ${snapshot.error}',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.secondaryText(context)),
              ),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final messages = snapshot.data ?? const <Map<String, dynamic>>[];
        if (messages.isEmpty) {
          return Center(
            child: Text(
              localizations.chatStartConversation,
              style: TextStyle(color: AppColors.secondaryText(context)),
            ),
          );
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
            );
          }
        });

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(18),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            final isMine = message['sender_uid'] == _user?.id;
            final isAdminMessage = message['sender_is_admin'] == true;
            final createdAt = DateTime.tryParse(
              message['created_at']?.toString() ?? '',
            )?.toLocal();
            return Align(
              alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: (MediaQuery.sizeOf(context).width * 0.72).clamp(
                    220,
                    560,
                  ),
                ),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: isMine
                      ? AppColors.primary
                      : AppColors.surface(context),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isMine ? 18 : 5),
                    bottomRight: Radius.circular(isMine ? 5 : 18),
                  ),
                  border: isMine
                      ? null
                      : Border.all(
                          color: AppColors.secondaryText(
                            context,
                          ).withValues(alpha: 0.12),
                        ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isMine ? 0.08 : 0.04,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isAdmin)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          isAdminMessage
                              ? localizations.you
                              : _selectedCustomerName ?? localizations.customer,
                          style: TextStyle(
                            fontSize: 11,
                            color: isMine ? Colors.white70 : AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    Text(
                      message['body']?.toString() ?? '',
                      style: TextStyle(
                        color: isMine ? Colors.white : AppColors.text(context),
                      ),
                    ),
                    if (createdAt != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            TimeOfDay.fromDateTime(createdAt).format(context),
                            style: TextStyle(
                              fontSize: 10,
                              color: isMine
                                  ? Colors.white70
                                  : AppColors.secondaryText(context),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMessageComposer() {
    final localizations = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        color: AppColors.surface(context),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                minLines: 1,
                maxLines: 5,
                maxLength: 4000,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: localizations.chatMessageHint,
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.background(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _isSending ? null : _sendMessage,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              icon: _isSending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send),
              tooltip: localizations.sendMessage,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String error, VoidCallback onRetry) {
    final localizations = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.secondaryText(context)),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(localizations.retry),
            ),
          ],
        ),
      ),
    );
  }
}
