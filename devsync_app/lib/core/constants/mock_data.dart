// lib/core/constants/mock_data.dart
class MockData {
  static const List<Map<String, dynamic>> projects = [
    {
      "projectId": "p1",
      "title": "FlutterFlow",
      "owner": "flutter-community",
      "description": "A visual app builder for Flutter that lets developers create beautiful UIs with drag-and-drop.",
      "skills": ["Flutter", "Dart", "UI"],
      "difficulty": "Intermediate"
    },
    {
      "projectId": "p2",
      "title": "OpenAgent",
      "owner": "ai-labs",
      "description": "Open-source framework for building autonomous AI agents with tool use and memory.",
      "skills": ["Python", "AI", "LLM"],
      "difficulty": "Advanced"
    },
    {
      "projectId": "p3",
      "title": "DevBoard",
      "owner": "devtools-io",
      "description": "A unified developer dashboard for tracking PRs, issues, and CI/CD status across multiple repos.",
      "skills": ["React", "TypeScript", "Node.js"],
      "difficulty": "Intermediate"
    },
  ];

  static Map<String, dynamic> getProjectById(String id) {
    return projects.firstWhere(
      (element) => element['projectId'] == id,
      orElse: () => {
        "title": "Unknown Project",
        "owner": "unknown",
        "description": "No description available.",
        "skills": [],
        "difficulty": "Beginner"
      },
    );
  }
}