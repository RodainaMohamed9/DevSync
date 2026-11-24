
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';

import '../../data/models/project_model.dart';
import '../../data/repositories/project_repository.dart';

import '../cubit/projects_cubit.dart';
import '../cubit/projects_state.dart';

class CreateProjectScreen extends StatelessWidget {
  final ProjectModel? project;

  const CreateProjectScreen({
    super.key,
    this.project,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProjectsCubit(),
      child: _ProjectForm(project: project),
    );
  }
}

class _ProjectForm extends StatefulWidget {
  final ProjectModel? project;

  const _ProjectForm({this.project});

  @override
  State<_ProjectForm> createState() =>
      _ProjectFormState();
}

class _ProjectFormState extends State<_ProjectForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _repositoryController;
  late final TextEditingController _skillController;

  late List<String> _skills;
  late String _difficulty;
  late String _contributionType;

  bool get _isEditing => widget.project != null;

  @override
  void initState() {
    super.initState();

    final project = widget.project;

    _titleController = TextEditingController(
      text: project?.title ?? '',
    );

    _descriptionController = TextEditingController(
      text: project?.description ?? '',
    );

    _repositoryController = TextEditingController(
      text: project?.repositoryUrl ?? '',
    );

    _skillController = TextEditingController();

    _skills = List<String>.of(
      project?.requiredSkills ?? [],
    );

    _difficulty =
        project?.difficulty ?? 'Beginner';

    _contributionType =
        project?.contributionType ?? 'General';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _repositoryController.dispose();
    _skillController.dispose();

    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _addSkill() {
    final skill = _skillController.text.trim();

    if (skill.isEmpty) return;

    if (skill.length > 50) {
      _showMessage('Skill is too long.');
      return;
    }

    if (_skills.length >= 20) {
      _showMessage('Maximum 20 skills allowed.');
      return;
    }

    if (_skills.any(
      (item) =>
          item.toLowerCase() == skill.toLowerCase(),
    )) {
      _showMessage('This skill already exists.');
      return;
    }

    setState(() {
      _skills.add(skill);
      _skillController.clear();
    });
  }

  Future<void> _submit() async {
    final cubit = context.read<ProjectsCubit>();

    if (cubit.state.isOperating) return;

    if (!_formKey.currentState!.validate()) return;

    if (_skillController.text.trim().isNotEmpty) {
      _showMessage(
        'Add the entered skill before saving.',
      );
      return;
    }

    if (_skills.isEmpty) {
      _showMessage('Add at least one required skill.');
      return;
    }

    bool success;

    if (_isEditing) {
      success = await cubit.updateProject(
        projectId: widget.project!.projectId,
        title: _titleController.text.trim(),
        description:
            _descriptionController.text.trim(),
        requiredSkills: List.of(_skills),
        difficulty: _difficulty,
        repositoryUrl:
            _repositoryController.text.trim(),
        contributionType: _contributionType,
      );
    } else {
      final projectId = await cubit.createProject(
        title: _titleController.text.trim(),
        description:
            _descriptionController.text.trim(),
        requiredSkills: List.of(_skills),
        difficulty: _difficulty,
        repositoryUrl:
            _repositoryController.text.trim(),
        contributionType: _contributionType,
      );

      success = projectId != null;
    }

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    }
  }

  String? _requiredField(
    String? value,
    String label,
  ) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }

    return null;
  }

  String? _validateRepository(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return null;

    final uri = Uri.tryParse(text);

    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.toLowerCase() != 'github.com' ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.pathSegments.length != 2 ||
        uri.pathSegments.any(
          (segment) =>
              segment.isEmpty ||
              segment == '.' ||
              segment == '..' ||
              !RegExp(r'^[a-zA-Z0-9_.-]+$')
                  .hasMatch(segment),
        )) {
      return 'Enter a valid GitHub repository URL.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<DevSyncColors>()!;

    return BlocConsumer<ProjectsCubit, ProjectsState>(
      listenWhen: (previous, current) =>
          previous.operationStatus !=
          current.operationStatus,
      listener: (context, state) {
        if (state.operationStatus ==
            ProjectOperationStatus.failure) {
          _showMessage(
            state.operationMessage ??
                'Unable to save project.',
          );
        }
      },
      builder: (context, state) {
        final busy = state.isOperating;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppBar(
            title: Text(
              _isEditing
                  ? 'Edit Project'
                  : 'Create Project',
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 600,
                  ),
                  child: AbsorbPointer(
                    absorbing: busy,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _titleController,
                            maxLength: 100,
                            decoration:
                                const InputDecoration(
                              labelText: 'Project title',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                _requiredField(
                              value,
                              'Project title',
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller:
                                _descriptionController,
                            minLines: 4,
                            maxLines: 8,
                            maxLength: 2000,
                            decoration:
                                const InputDecoration(
                              labelText:
                                  'Project description',
                              alignLabelWithHint: true,
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                _requiredField(
                              value,
                              'Description',
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Required skills',
                            style: TextStyle(
                              color: colors.textMain,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller:
                                      _skillController,
                                  onSubmitted: (_) =>
                                      _addSkill(),
                                  decoration:
                                      const InputDecoration(
                                    hintText:
                                        'e.g. Flutter',
                                    border:
                                        OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: _addSkill,
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _skills
                                .map(
                                  (skill) => InputChip(
                                    label: Text(skill),
                                    onDeleted: () {
                                      setState(() {
                                        _skills.remove(
                                          skill,
                                        );
                                      });
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 24),
                          DropdownButtonFormField<String>(
                            initialValue: _difficulty,
                            decoration:
                                const InputDecoration(
                              labelText: 'Difficulty',
                              border: OutlineInputBorder(),
                            ),
                            items: ProjectRepository
                                .difficulties
                                .map(
                                  (value) =>
                                      DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _difficulty = value;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            initialValue:
                                _contributionType,
                            decoration:
                                const InputDecoration(
                              labelText:
                                  'Contribution type',
                              border: OutlineInputBorder(),
                            ),
                            items: ProjectRepository
                                .contributionTypes
                                .map(
                                  (value) =>
                                      DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _contributionType =
                                      value;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller:
                                _repositoryController,
                            keyboardType:
                                TextInputType.url,
                            maxLength: 500,
                            decoration:
                                const InputDecoration(
                              labelText:
                                  'GitHub repository (optional)',
                              hintText:
                                  'https://github.com/owner/repo',
                              border: OutlineInputBorder(),
                            ),
                            validator:
                                _validateRepository,
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed:
                                  busy ? null : _submit,
                              icon: busy
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child:
                                          CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      _isEditing
                                          ? Icons.save
                                          : Icons.add,
                                    ),
                              label: Text(
                                busy
                                    ? 'Saving...'
                                    : _isEditing
                                        ? 'Save Changes'
                                        : 'Publish Project',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
