import 'package:devsync/core/routes/app_router.dart';
import 'package:devsync/features/growth/models/skill_graph.dart';
import 'package:devsync/features/growth/presentation/widgets/graph/graph_canvas.dart';
import 'package:devsync/features/notifications/data/inbox_notification.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('project routes reject invalid ids', () {
    for (final id in [
      '',
      ' ',
      '.',
      '..',
      'a/b',
      'a\n',
      List.filled(201, 'a').join(),
    ]) {
      expect(AppRouter.isValidProjectId(id), isFalse, reason: id);
    }
    expect(AppRouter.isValidProjectId('project-123'), isTrue);
  });

  test('RTL mirrors siblings but keeps dependency depth and node size', () {
    final graph = SkillGraph.fromJson({
      'schemaVersion': 2,
      'title': 'Graph',
      'insight': 'Test',
      'steps': List.generate(
        8,
        (i) => {
          'id': 'n$i',
          'skill': 'Skill $i',
          'reason': 'Reason',
          'task': 'Task',
          'objectives': ['One', 'Two'],
          'dependencies': i == 0
              ? <String>[]
              : i < 3
              ? ['n0']
              : ['n${i - 1}'],
        },
      ),
    });
    final ltr = GraphLayout(graph);
    final rtl = GraphLayout(graph, rtl: true);
    expect(ltr.size, rtl.size);
    for (final id in ltr.rects.keys) {
      final a = ltr.rects[id]!;
      final b = rtl.rects[id]!;
      expect(b.left, closeTo(ltr.size.width - a.right, 0.001));
      expect(b.top, a.top);
      expect(b.size, a.size);
    }
    expect(ltr.rects['n1']!.left, lessThan(ltr.rects['n2']!.left));
    expect(rtl.rects['n1']!.left, greaterThan(rtl.rects['n2']!.left));
  });

  test('Arabic notification translates template and preserves raw values', () {
    final item = InboxNotification.chat(
      projectId: 'p',
      projectTitle: 'Home',
      senderName: 'Developer',
      preview: 'Settings',
      count: 2,
      messageIds: ['a', 'b'],
      createdAt: null,
    );
    final ar = item.messageForLanguage('ar');
    expect(ar, contains('رسائل جديدة'));
    expect(ar, contains('Home'));
    expect(ar, contains('Developer'));
    expect(ar, contains('Settings'));
    expect(item.messageForLanguage('en'), item.message);
  });
}
