
import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectModel {
  final String projectId;
  final String ownerId;
  final String ownerName;
  final String title;
  final String description;
  final List<String> requiredSkills;
  final String difficulty;
  final String contributionType;
  final String repositoryUrl;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProjectModel({
    required this.projectId,
    required this.ownerId,
    required this.ownerName,
    required this.title,
    required this.description,
    required this.requiredSkills,
    required this.difficulty,
    required this.repositoryUrl,
    required this.status,
    this.contributionType = 'General',
    this.createdAt,
    this.updatedAt,
  });

  bool get isOpen => status == 'open';

  static DateTime? _parseDate(dynamic value) {
    return value is Timestamp ? value.toDate() : null;
  }

  factory ProjectModel.fromMap(
    Map<String, dynamic> map,
    String id,
  ) {
    final skills = map['requiredSkills'];

    return ProjectModel(
      projectId: id,
      ownerId: map['ownerId']?.toString() ?? '',
      ownerName: map['ownerName']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      requiredSkills: skills is List
          ? skills.whereType<String>().toList()
          : [],
      difficulty: map['difficulty']?.toString() ?? '',
      contributionType:
          map['contributionType']?.toString() ?? 'General',
      repositoryUrl:
          map['repositoryUrl']?.toString() ?? '',
      status: map['status']?.toString() ?? '',
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'ownerName': ownerName,
      'title': title,
      'description': description,
      'requiredSkills': requiredSkills,
      'difficulty': difficulty,
      'contributionType': contributionType,
      'repositoryUrl': repositoryUrl,
      'status': status,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toAIMap() {
    return {
      'projectId': projectId,
      'title': title,
      'description': description,
      'requiredSkills': requiredSkills,
      'difficulty': difficulty,
      'contributionType': contributionType,
    };
  }

  Map<String, dynamic> toCardMap() {
    return {
      'projectId': projectId,
      'ownerId': ownerId,
      'owner': ownerName,
      'title': title,
      'description': description,
      'skills': requiredSkills,
      'difficulty': difficulty,
      'contributionType': contributionType,
      'repositoryUrl': repositoryUrl,
      'status': status,
    };
  }
}
