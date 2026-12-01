part of 'create_project_screen.dart';

class _ProjectForm extends StatefulWidget {
  final ProjectModel? project;

  const _ProjectForm({this.project});

  @override
  State<_ProjectForm> createState() => _ProjectFormState();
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

  List<TaskData> _draftTasks = [];
  late final String _draftProjectId = FirebaseFirestore.instance
      .collection('projects')
      .doc()
      .id;
  Future<void> _openPlan() async {
    if (_isEditing) {
      await AppRoutes.openWorkspace(context, widget.project!.projectId);
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final project = <String, dynamic>{
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'requiredSkills': _skills,
      'difficulty': _difficulty,
      'contributionType': _contributionType,
      'repositoryUrl': _repositoryController.text.trim(),
    };
    final draft = await AppRoutes.openPlanEditor(
      context,
      tasks: _draftTasks,
      members: [
        {'uid': user.uid, 'name': user.displayName ?? 'Me', 'owner': true},
      ],
      project:
          _titleController.text.trim().isNotEmpty &&
              _descriptionController.text.trim().isNotEmpty &&
              _skills.isNotEmpty
          ? project
          : null,
    );
    if (mounted &&
        FirebaseAuth.instance.currentUser?.uid == user.uid &&
        draft != null) {
      setState(() => _draftTasks = draft);
    }
  }

  bool get _isEditing => widget.project != null;

  bool _isOperating(ProjectsStates state) {
    if (state is ProjectsSuccessState) {
      return state.isOperating;
    }

    if (state is ProjectsEmptyState) {
      return state.isOperating;
    }

    return false;
  }

  ProjectOperationStatus _operationStatus(ProjectsStates state) {
    if (state is ProjectsSuccessState) {
      return state.operationStatus;
    }

    if (state is ProjectsEmptyState) {
      return state.operationStatus;
    }

    return ProjectOperationStatus.idle;
  }

  String? _operationMessage(ProjectsStates state) {
    if (state is ProjectsSuccessState) {
      return state.operationMessage;
    }

    if (state is ProjectsEmptyState) {
      return state.operationMessage;
    }

    return null;
  }

  @override
  void initState() {
    super.initState();

    final project = widget.project;

    _titleController = TextEditingController(text: project?.title ?? '');

    _descriptionController = TextEditingController(
      text: project?.description ?? '',
    );

    _repositoryController = TextEditingController(
      text: project?.repositoryUrl ?? '',
    );

    _skillController = TextEditingController();

    _skills = List<String>.of(project?.requiredSkills ?? []);

    _difficulty = project?.difficulty ?? 'Beginner';

    _contributionType = project?.contributionType ?? 'General';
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
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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

    if (_skills.any((item) => item.toLowerCase() == skill.toLowerCase())) {
      _showMessage('This skill already exists.');
      return;
    }

    setState(() {
      _skills.add(skill);
      _skillController.clear();
    });
  }

  Future<void> _pickRepository() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final uid = user.uid;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != uid) return;
      final username = snapshot.data()?['githubUsername']?.toString() ?? '';
      final selected = await AppRoutes.pickRepository(context, username);
      if (!mounted ||
          FirebaseAuth.instance.currentUser?.uid != uid ||
          selected == null) {
        return;
      }
      setState(() {
        _repositoryController.text = selected.url;
        if (_titleController.text.trim().isEmpty) {
          _titleController.text = selected.name.length > 100
              ? selected.name.substring(0, 100)
              : selected.name;
        }
        if (_descriptionController.text.trim().isEmpty) {
          _descriptionController.text = selected.description.length > 2000
              ? selected.description.substring(0, 2000)
              : selected.description;
        }
        if (selected.language.isNotEmpty &&
            selected.language.length <= 50 &&
            _skills.length < 20 &&
            !_skills.any(
              (s) => s.toLowerCase() == selected.language.toLowerCase(),
            )) {
          _skills.add(selected.language);
        }
      });
    } catch (_) {
      if (mounted) _showMessage('Unable to open your repositories. Try again.');
    }
  }

  Future<void> _submit() async {
    final cubit = context.read<ProjectsCubit>();

    if (_isOperating(cubit.state)) return;

    if (!_formKey.currentState!.validate()) return;

    if (_skillController.text.trim().isNotEmpty) {
      _showMessage('Add the entered skill before saving.');
      return;
    }

    if (_skills.isEmpty) {
      _showMessage('Add at least one required skill.');
      return;
    }

    final bool success;

    if (_isEditing) {
      success = await cubit.updateProject(
        projectId: widget.project!.projectId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        requiredSkills: List.of(_skills),
        difficulty: _difficulty,
        repositoryUrl: _repositoryController.text.trim(),
        contributionType: _contributionType,
      );
    } else {
      final projectId = await cubit.createProject(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        requiredSkills: List.of(_skills),
        difficulty: _difficulty,
        repositoryUrl: _repositoryController.text.trim(),
        contributionType: _contributionType,
        initialTasks: _draftTasks,
        draftProjectId: _draftProjectId,
      );

      success = projectId != null;
    }

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    }
  }

  String? _requiredField(String? value, String label) {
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
              !RegExp(r'^[a-zA-Z0-9_.-]+$').hasMatch(segment),
        )) {
      return 'Enter a valid GitHub repository URL.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return BlocConsumer<ProjectsCubit, ProjectsStates>(
      listenWhen: (previous, current) =>
          _operationStatus(previous) != _operationStatus(current),
      listener: (context, state) {
        if (_operationStatus(state) == ProjectOperationStatus.failure) {
          _showMessage(_operationMessage(state) ?? 'Unable to save project.');
        }
      },
      builder: (context, state) {
        final busy = _isOperating(state);

        return Scaffold(
          backgroundColor: colors.background,
          appBar: DevSyncAppBar(
            title: Text(_isEditing ? 'Edit project' : 'Create project'),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: AbsorbPointer(
                          absorbing: busy,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const ProjectFieldLabel(text: 'Project title'),
                                ProjectStyledTextField(
                                  controller: _titleController,
                                  hintText: 'e.g. OpenStudy Mobile App',
                                  maxLength: 100,
                                  validator: (value) =>
                                      _requiredField(value, 'Project title'),
                                ),
                                const SizedBox(height: 14),
                                const ProjectFieldLabel(
                                  text: 'Project description',
                                ),
                                ProjectStyledTextField(
                                  controller: _descriptionController,
                                  hintText: 'Describe what you are building and what kind of help you need...',
                                  minLines: 4,
                                  maxLines: 8,
                                  maxLength: 2000,
                                  validator: (value) =>
                                      _requiredField(value, 'Description'),
                                ),
                                const SizedBox(height: 14),
                                ProjectSkillsSelector(
                                  controller: _skillController,
                                  skills: _skills,
                                  onAddSkill: _addSkill,
                                  onRemoveSkill: (skill) {
                                    setState(() {
                                      _skills.remove(skill);
                                    });
                                  },
                                ),
                                const SizedBox(height: 20),
                                const ProjectFieldLabel(text: 'Difficulty'),
                                ProjectStyledDropdown(
                                  value: _difficulty,
                                  items: ProjectRepository.difficulties,
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        _difficulty = value;
                                      });
                                    }
                                  },
                                ),
                                const SizedBox(height: 16),
                                const ProjectFieldLabel(
                                  text: 'Contribution type',
                                ),
                                ProjectStyledDropdown(
                                  value: _contributionType,
                                  items: ProjectRepository.contributionTypes,
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        _contributionType = value;
                                      });
                                    }
                                  },
                                ),
                                const SizedBox(height: 16),
                                const ProjectFieldLabel(
                                  text: 'GitHub repository',
                                  isOptional: true,
                                ),
                                OutlinedButton.icon(
                                  onPressed: busy ? null : _pickRepository,
                                  icon: const Icon(Icons.folder_open_outlined),
                                  label: const Text(
                                    'Choose from my GitHub repositories',
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ProjectStyledTextField(
                                  controller: _repositoryController,
                                  hintText: 'https://github.com/owner/repo',
                                  keyboardType: TextInputType.url,
                                  maxLength: 500,
                                  validator: _validateRepository,
                                ),
                                const SizedBox(height: 20),
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Project execution plan',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          _isEditing
                                              ? 'Manage the shared plan, task assignments and dependencies.'
                                              : '${_draftTasks.length} planned tasks. Define roles and milestones before publishing.',
                                        ),
                                        const SizedBox(height: 10),
                                        OutlinedButton.icon(
                                          onPressed: busy ? null : _openPlan,
                                          icon: const Icon(
                                            Icons.account_tree_outlined,
                                          ),
                                          label: Text(
                                            _isEditing
                                                ? 'Open shared workspace'
                                                : 'Design project plan',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 26),
                                Container(
                                  width: double.infinity,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    gradient: busy
                                        ? null
                                        : LinearGradient(
                                            colors: [
                                              colors.secondary,
                                              colors.primary,
                                            ],
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                          ),
                                    color: busy
                                        ? colors.border.withValues(alpha: 0.5)
                                        : null,
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: busy
                                        ? null
                                        : [
                                            BoxShadow(
                                              color: colors.primary.withValues(
                                                alpha: 0.25,
                                              ),
                                              blurRadius: 12,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: busy ? null : _submit,
                                      borderRadius: BorderRadius.circular(14),
                                      child: Center(
                                        child: busy
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Colors.white,
                                                    ),
                                              )
                                            : Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    _isEditing
                                                        ? Icons.check_rounded
                                                        : Icons.add_rounded,
                                                    size: 20,
                                                    color: Colors.white,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    _isEditing
                                                        ? 'Save Changes'
                                                        : 'Publish Project',
                                                    style: const TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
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
              ],
            ),
          ),
        );
      },
    );
  }
}
