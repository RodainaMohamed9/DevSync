import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/project_model.dart';
import '../../../../core/network/api_client.dart';

class ProjectRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ProjectRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  static const difficulties = ['Beginner', 'Intermediate', 'Advanced'];

  static const contributionTypes = [
    'General',
    'Feature',
    'Bug Fix',
    'Documentation',
    'Testing',
    'UI/UX',
    'Refactoring',
  ];

  CollectionReference<Map<String, dynamic>> get _projects =>
      _firestore.collection('projects');

  User get _verifiedUser {
    final user = _auth.currentUser;

    if (user == null || !user.emailVerified) {
      throw StateError('Verified account required.');
    }

    return user;
  }

  String get _uid => _verifiedUser.uid;

  DocumentReference<Map<String, dynamic>> _projectRef(String projectId) {
    if (projectId.trim().isEmpty || projectId.contains('/')) {
      throw ArgumentError('Invalid project ID.');
    }

    return _projects.doc(projectId);
  }

  List<ProjectModel> _parseProjects(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs
        .map((doc) => ProjectModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  // ========================================
  // VALIDATION
  // ========================================

  Map<String, dynamic> _validateProject({
    required String title,
    required String description,
    required List<String> requiredSkills,
    required String difficulty,
    required String repositoryUrl,
    required String contributionType,
  }) {
    final cleanTitle = title.trim();
    final cleanDescription = description.trim();
    final url = repositoryUrl.trim();

    final uniqueSkills = <String, String>{};

    for (final skill in requiredSkills) {
      final value = skill.trim();

      if (value.isNotEmpty) {
        uniqueSkills.putIfAbsent(value.toLowerCase(), () => value);
      }
    }

    final skills = uniqueSkills.values.toList();

    if (cleanTitle.isEmpty || cleanDescription.isEmpty || skills.isEmpty) {
      throw ArgumentError('Please complete all required fields.');
    }

    if (cleanTitle.length > 100 ||
        cleanDescription.length > 2000 ||
        skills.length > 20 ||
        skills.any((skill) => skill.length > 50)) {
      throw ArgumentError('Project information is too long.');
    }

    if (!difficulties.contains(difficulty)) {
      throw ArgumentError('Invalid difficulty level.');
    }

    if (!contributionTypes.contains(contributionType)) {
      throw ArgumentError('Invalid contribution type.');
    }

    if (url.isNotEmpty) {
      final uri = Uri.tryParse(url);

      if (url.length > 500 ||
          uri == null ||
          uri.scheme != 'https' ||
          uri.host != 'github.com' ||
          uri.userInfo.isNotEmpty ||
          uri.hasPort ||
          uri.hasQuery ||
          uri.hasFragment ||
          uri.pathSegments.length != 2 ||
          uri.pathSegments.any(
            (segment) =>
                !RegExp(r'^[a-zA-Z0-9_.-]+$').hasMatch(segment) ||
                segment == '.' ||
                segment == '..',
          )) {
        throw ArgumentError('Enter a valid GitHub repository URL.');
      }
    }

    return {
      'title': cleanTitle,
      'description': cleanDescription,
      'requiredSkills': skills,
      'difficulty': difficulty,
      'repositoryUrl': url,
      'contributionType': contributionType,
    };
  }

  // ========================================
  // CREATE PROJECT
  // ========================================

  Future<String> createProject({
    required String title,
    required String description,
    required List<String> requiredSkills,
    required String difficulty,
    required String repositoryUrl,
    String contributionType = 'General',
    List<Map<String, dynamic>> initialTasks = const [],
    String? draftProjectId,
  }) async {
    final user = _verifiedUser;

    final data = _validateProject(
      title: title,
      description: description,
      requiredSkills: requiredSkills,
      difficulty: difficulty,
      repositoryUrl: repositoryUrl,
      contributionType: contributionType,
    );

    if (initialTasks.isNotEmpty) {
      final id = draftProjectId ?? _projects.doc().id;
      final result = await ApiClient().post(
        '/api/project-workspaces/create',
        body: {'projectId': id, 'project': data, 'tasks': initialTasks},
      );
      if (result['projectId'] != id)
        throw StateError('Unexpected project response.');
      return id;
    }
    final reference = await _projects.add({
      ...data,
      'ownerId': user.uid,
      'ownerName': user.displayName ?? '',
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return reference.id;
  }

  // ========================================
  // GET PROJECT BY ID
  // ========================================

  Future<ProjectModel?> getProjectById(String projectId) async {
    final uid = _uid;

    final snapshot = await _projectRef(projectId).get();

    if (_auth.currentUser?.uid != uid) {
      throw StateError('Authentication session changed.');
    }

    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      return null;
    }

    return ProjectModel.fromMap(data, snapshot.id);
  }

  // ========================================
  // WATCH PROJECT DETAILS
  // ========================================

  Stream<ProjectModel?> watchProject(String projectId) {
    final uid = _uid;

    return _projectRef(projectId).snapshots().map((snapshot) {
      if (_auth.currentUser?.uid != uid) {
        throw StateError('Authentication session changed.');
      }

      final data = snapshot.data();

      if (!snapshot.exists || data == null) {
        return null;
      }

      return ProjectModel.fromMap(data, snapshot.id);
    });
  }

  // ========================================
  // EXPLORE PROJECTS
  // ========================================

  Query<Map<String, dynamic>> _openProjectsQuery() {
    return _projects
        .where('status', isEqualTo: 'open')
        .orderBy('createdAt', descending: true)
        .limit(100);
  }

  Stream<List<ProjectModel>> watchOpenProjects() {
    final uid = _uid;

    return _openProjectsQuery().snapshots().map((snapshot) {
      if (_auth.currentUser?.uid != uid) {
        throw StateError('Authentication session changed.');
      }

      return _parseProjects(snapshot)
          .where((project) => project.ownerId != uid)
          .toList();
    });
  }

  // ========================================
  // AI CANDIDATES
  // ========================================

  Future<List<ProjectModel>> getOpenProjects() async {
    final uid = _uid;

    final snapshot = await _openProjectsQuery().get();

    if (_auth.currentUser?.uid != uid) {
      throw StateError('Authentication session changed.');
    }

    return _parseProjects(snapshot)
        .where((project) => project.ownerId != uid)
        .toList();
  }

  // ========================================
  // MY PROJECTS
  // ========================================

  Stream<List<ProjectModel>> watchMyProjects() {
    final uid = _uid;

    return _projects
        .where('ownerId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          if (_auth.currentUser?.uid != uid) {
            throw StateError('Authentication session changed.');
          }

          return _parseProjects(snapshot);
        });
  }

  // ========================================
  // UPDATE PROJECT DETAILS
  // ========================================

  Future<void> updateProject({
    required String projectId,
    required String title,
    required String description,
    required List<String> requiredSkills,
    required String difficulty,
    required String repositoryUrl,
    String contributionType = 'General',
  }) async {
    final data = _validateProject(
      title: title,
      description: description,
      requiredSkills: requiredSkills,
      difficulty: difficulty,
      repositoryUrl: repositoryUrl,
      contributionType: contributionType,
    );

    await _updateOwnedProject(projectId, data);
  }

  // ========================================
  // UPDATE PROJECT STATUS
  // ========================================

  Future<void> deleteProject(String projectId) async {
    final uid = _uid;
    _projectRef(projectId);
    await ApiClient().post(
      '/api/project-workspaces/${Uri.encodeComponent(projectId)}/delete',
      body: const {},
    );
    if (_auth.currentUser?.uid != uid) {
      throw StateError('Authentication session changed.');
    }
  }

  Future<void> updateProjectStatus(String projectId, String status) async {
    if (!['open', 'closed'].contains(status)) {
      throw ArgumentError('Invalid project status.');
    }

    await _updateOwnedProject(projectId, {'status': status});
  }

  // ========================================
  // OWNER-PROTECTED UPDATE
  // ========================================

  Future<void> _updateOwnedProject(
    String projectId,
    Map<String, dynamic> data,
  ) async {
    final uid = _uid;
    final reference = _projectRef(projectId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (_auth.currentUser?.uid != uid ||
          !snapshot.exists ||
          snapshot.data()?['ownerId'] != uid) {
        throw StateError('Unauthorized operation.');
      }

      transaction.update(reference, {
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
