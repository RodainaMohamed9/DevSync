
import 'package:flutter/material.dart';

import '../../projects/data/models/discovery_project.dart';

import '../data/repositories/feedback_repository.dart';
import '../models/recommendation_model.dart';
import '../models/recommendation_result.dart';

class RecommendationFeedback extends StatefulWidget {
  final DiscoveryProject project;
  final Recommendation recommendation;
  final RecommendationResult result;

  const RecommendationFeedback({
    super.key,
    required this.project,
    required this.recommendation,
    required this.result,
  });

  @override
  State<RecommendationFeedback> createState() =>
      _RecommendationFeedbackState();
}

class _RecommendationFeedbackState
    extends State<RecommendationFeedback> {
  final FeedbackRepository _repository =
      FeedbackRepository();

  late Stream<bool?> _feedbackStream;

  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _initializeStream();
  }

  void _initializeStream() {
    _feedbackStream = _repository.watchFeedback(
      project: widget.project,
      result: widget.result,
    );
  }

  @override
  void didUpdateWidget(
    covariant RecommendationFeedback oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.project.uniqueKey !=
            widget.project.uniqueKey ||
        oldWidget.result.promptVersion !=
            widget.result.promptVersion ||
        oldWidget.result.source !=
            widget.result.source) {
      _initializeStream();
    }
  }

  Future<void> _submit(
    bool liked,
    bool? currentFeedback,
  ) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      if (currentFeedback == liked) {
        await _repository.removeFeedback(
          project: widget.project,
          result: widget.result,
        );
      } else {
        await _repository.submitFeedback(
          project: widget.project,
          recommendation: widget.recommendation,
          result: widget.result,
          liked: liked,
        );
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to submit feedback.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool?>(
      stream: _feedbackStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text(
            'Feedback temporarily unavailable.',
          );
        }

        final current = snapshot.data;

        final disabled = _busy ||
            snapshot.connectionState ==
                ConnectionState.waiting;

        return Row(
          children: [
            const Expanded(
              child: Text(
                'Was this recommendation helpful?',
                style: TextStyle(fontSize: 12),
              ),
            ),
            IconButton(
              tooltip: 'Helpful',
              onPressed: disabled
                  ? null
                  : () => _submit(true, current),
              icon: Icon(
                current == true
                    ? Icons.thumb_up
                    : Icons.thumb_up_outlined,
              ),
            ),
            IconButton(
              tooltip: 'Not helpful',
              onPressed: disabled
                  ? null
                  : () => _submit(false, current),
              icon: Icon(
                current == false
                    ? Icons.thumb_down
                    : Icons.thumb_down_outlined,
              ),
            ),
          ],
        );
      },
    );
  }
}
