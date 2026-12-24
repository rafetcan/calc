import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../services/poll_service.dart';

/// Ekranın üstünde duran, tuşları engellemeyen küçük soru kartı.
class PollCard extends StatelessWidget {
  const PollCard({super.key, required this.pollService});

  final PollService pollService;

  Future<void> _open(BuildContext context, Poll poll) async {
    final messenger = ScaffoldMessenger.of(context);
    final answered = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _PollSheet(poll: poll, pollService: pollService),
    );
    if (answered == true) {
      messenger.showSnackBar(SnackBar(content: Text('poll.thanks'.tr())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: pollService,
      builder: (context, _) {
        final poll = pollService.visiblePoll;
        if (poll == null) return const SizedBox.shrink();
        final colors = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Material(
            color: colors.secondaryContainer,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _open(context, poll),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                      child: Row(
                        children: [
                          Icon(Icons.how_to_vote_outlined,
                              color: colors.onSecondaryContainer),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'poll.question'.tr(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  TextStyle(color: colors.onSecondaryContainer),
                            ),
                          ),
                          Icon(Icons.chevron_right,
                              color: colors.onSecondaryContainer),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'promo.close'.tr(),
                  onPressed: pollService.dismiss,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PollSheet extends StatefulWidget {
  const _PollSheet({required this.poll, required this.pollService});

  final Poll poll;
  final PollService pollService;

  @override
  State<_PollSheet> createState() => _PollSheetState();
}

class _PollSheetState extends State<_PollSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _answer({String? optionId, String? text}) {
    widget.pollService.answer(optionId: optionId, text: text);
    Navigator.pop(context, true);
  }

  void _sendText() {
    if (_controller.text.trim().isEmpty) return;
    _answer(text: _controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).toLanguageTag();
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'poll.question'.tr(),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          for (final option in widget.poll.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: () => _answer(optionId: option.id),
                child:
                    Text(option.label(language), textAlign: TextAlign.center),
              ),
            ),
          TextField(
            controller: _controller,
            maxLength: PollService.maxTextLength,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _sendText(),
            decoration: InputDecoration(
              hintText: 'poll.other'.tr(),
              suffixIcon: IconButton(
                icon: const Icon(Icons.send),
                tooltip: 'feedback.submit'.tr(),
                onPressed: _sendText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
