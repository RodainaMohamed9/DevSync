
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../projects/data/models/discovery_project.dart';

class SavedProjectModel {
  final String id;
  final DiscoveryProject project;
  final DateTime? savedAt;

  const SavedProjectModel({
    required this.id,
    required this.project,
    this.savedAt,
  });

  static String documentId(String uniqueKey) {
    return Uri.encodeComponent(uniqueKey);
  }

  factory SavedProjectModel.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    final source = data['source'] == 'github'
        ? ProjectSource.github
        : ProjectSource.devsync;

    final rawSkills = data['requiredSkills'];
    final timestamp = data['savedAt'];

    return SavedProjectModel(
      id: id,
      savedAt: timestamp is Timestamp
          ? timestamp.toDate()
          : null,
      project: DiscoveryProject(
        projectId: data['projectId'] as String,
        source: source,
        ownerId: source == ProjectSource.devsync
            ? data['ownerId'] as String?
            : null,
        ownerName: data['ownerName']?.toString() ?? '',
        title: data['title']?.toString() ?? '',
        description:
            data['description']?.toString() ?? '',
        requiredSkills: rawSkills is List
            ? rawSkills.whereType<String>().toList()
            : [],
        difficulty:
            data['difficulty']?.toString() ?? 'Unknown',
        contributionType:
            data['contributionType']?.toString() ??
                'General',
        repositoryUrl:
            data['repositoryUrl']?.toString() ?? '',
        issuesUrl: data['issuesUrl'] as String?,
        status: 'saved',
        stars: (data['stars'] as num?)?.toInt(),
        forks: (data['forks'] as num?)?.toInt(),
        openIssues:
            (data['openIssues'] as num?)?.toInt(),
        license: data['license'] as String?,
      ),
    );
  }

  static Map<String, dynamic> toMap(
    DiscoveryProject project,
  ) {
    return {
      'projectId': project.projectId,
      'source': project.source.name,
      'ownerId': project.ownerId,
      'ownerName': project.ownerName,
      'title': project.title,
      'description': project.description,
      'requiredSkills': project.requiredSkills,
      'difficulty': project.difficulty,
      'contributionType': project.contributionType,
      'repositoryUrl': project.repositoryUrl,
      'issuesUrl': project.issuesUrl,
      'stars': project.stars,
      'forks': project.forks,
      'openIssues': project.openIssues,
      'license': project.license,
      'savedAt': FieldValue.serverTimestamp(),
    };
  }
}
