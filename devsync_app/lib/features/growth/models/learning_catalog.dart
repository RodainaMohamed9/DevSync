/// Curated choices; only the selected labels go to the learning API.
/// Custom topics support technologies that are not in this catalog.
class LearningCatalog {
  static const fields = <String, Map<String, String>>{
    'Mobile Development': {
      'Flutter': 'Dart',
      'React Native': 'TypeScript',
      'Android Native': 'Kotlin',
      'iOS Native': 'Swift',
      'Kotlin Multiplatform': 'Kotlin',
      'Android (Java)': 'Java',
    },
    'Frontend Development': {
      'React': 'TypeScript',
      'Angular': 'TypeScript',
      'Vue.js': 'JavaScript',
      'Next.js': 'TypeScript',
      'HTML & CSS': '',
      'Vanilla JavaScript': 'JavaScript',
    },
    'Backend Development': {
      'Node.js / Express': 'JavaScript',
      'ASP.NET Core': 'C#',
      'Spring Boot': 'Java',
      'Django': 'Python',
      'FastAPI': 'Python',
      'Laravel': 'PHP',
      'Go': 'Go',
      'NestJS': 'TypeScript',
    },
    'AI & Data Science': {
      'Machine Learning': 'Python',
      'Deep Learning': 'Python',
      'Data Analysis': 'Python',
      'Generative AI': 'Python',
      'Computer Vision': 'Python',
      'NLP': 'Python',
    },
    'Explore my potential': {
      'Programming fundamentals': '',
      'Python': 'Python',
      'C++': 'C++',
      'Java': 'Java',
      'Rust': 'Rust',
      'SQL': 'SQL',
    },
  };
  static const concepts = <String>[
    'State Management',
    'Clean Architecture',
    'SOLID & Design Patterns',
    'Data Structures & Algorithms',
    'REST API Design',
    'Database Design',
    'Authentication & Security',
    'Testing',
    'Git & GitHub',
    'Performance Optimization',
    'System Design',
    'Concurrency & Async Programming',
  ];
}
