class GrowthResources {
  GrowthResources._();

  static Uri roadmap(String goal, String title) {
    final t = title.toLowerCase();
    String path = '';
    if (goal == 'Backend Development') {
      path = 'backend';
    } else if (goal == 'Frontend Development') {
      path = 'frontend';
    } else if (goal == 'AI & Data Science') {
      path = 'ai-data-scientist';
    } else if (goal == 'Mobile Development' || goal == 'Explore my potential') {
      if (t.contains('flutter') || t.contains('dart')) {
        path = 'flutter';
      } else if (t.contains('android') || t.contains('kotlin')) {
        path = 'android';
      } else if (t.contains('ios') || t.contains('swift')) {
        path = 'ios';
      } else if (t.contains('backend')) {
        path = 'backend';
      } else if (t.contains('frontend')) {
        path = 'frontend';
      }
    }
    return Uri.https('roadmap.sh', '/$path');
  }

  static Uri learning(String skill) {
    final s = skill.toLowerCase();
    if (s.contains('flutter')) return Uri.https('docs.flutter.dev', '/');
    if (s.contains('dart')) return Uri.https('dart.dev', '/guides');
    if (s.contains('bloc') || s.contains('cubit')) {
      return Uri.https('bloclibrary.dev', '/');
    }
    if (s.contains('python')) return Uri.https('docs.python.org', '/3/');
    if (s.contains('javascript') || s.contains('html') || s.contains('css')) {
      return Uri.https('developer.mozilla.org', '/en-US/');
    }
    if (s.contains('react')) return Uri.https('react.dev', '/learn');
    if (s.contains('firebase')) {
      return Uri.https('firebase.google.com', '/docs');
    }
    return Uri.https('www.google.com', '/search', {
      'q': '$skill official developer documentation',
    });
  }

  static Uri practice(String skill) =>
      Uri.https('github.com', '/search', {'q': skill, 'type': 'repositories'});
}
