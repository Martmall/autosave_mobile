import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';

class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key, required this.bookingId});
  final int bookingId;

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  int _rating = 0;
  final _commentCtrl = TextEditingController();
  final Set<String> _tags = {};

  static const _availableTags = [
    'Clean', 'On time', 'Friendly', 'Spotless interior',
    'Good communication', 'Fair pricing',
  ];

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Rate your trip'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        children: [
          const Text(
            'Your feedback keeps vendors honest',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),

          const SizedBox(height: 32),

          // Star rating.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final active = i < _rating;
              return GestureDetector(
                onTap: () => setState(() => _rating = i + 1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    active ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 44,
                    color: active ? AppColors.gold600 : AppColors.borderStrong,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              _rating == 0 ? 'Tap a star' : '$_rating out of 5',
              style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary,
              ),
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'What was great?',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availableTags.map((tag) {
              final selected = _tags.contains(tag);
              return GestureDetector(
                onTap: () => setState(() {
                  selected ? _tags.remove(tag) : _tags.add(tag);
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.navy900 : Colors.white,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: selected ? AppColors.navy900 : AppColors.border,
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      fontSize: 12,
                      color: selected ? Colors.white : AppColors.inkSoft,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          const Text(
            'Tell others how it went',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _commentCtrl,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Clean car, fuel was full on pickup…',
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SafeArea(
          top: false,
          child: AppButton.accent(
            label: 'Submit review',
            onPressed: _rating > 0
                ? () {
                    // TODO: wire to review API when endpoint is ready.
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Thanks for your feedback!')),
                    );
                    context.go('/home');
                  }
                : null,
          ),
        ),
      ),
    );
  }
}
