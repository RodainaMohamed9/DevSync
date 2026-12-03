import 'package:devsync/core/widgets/devsync_app_bar.dart';

import 'dart:async';

import 'package:devsync/core/localization/tr_material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/services/owned_repositories_service.dart';

class GithubRepositoriesScreen extends StatefulWidget {
  final String username;
  final bool picker, publicOnly;
  const GithubRepositoriesScreen({
    super.key,
    required this.username,
    this.picker = false,
    this.publicOnly = false,
  });
  @override
  State<GithubRepositoriesScreen> createState() =>
      _GithubRepositoriesScreenState();
}

class _GithubRepositoriesScreenState extends State<GithubRepositoriesScreen> {
  final _service = OwnedRepositoriesService();
  final _uid = FirebaseAuth.instance.currentUser?.uid;
  final _items = <OwnedRepository>[];
  late final StreamSubscription<User?> _session;
  bool _busy = false, _next = true, _ended = false;
  int _page = 1;
  String? _error;
  String _query = '';
  @override
  void initState() {
    super.initState();
    _session = FirebaseAuth.instance.userChanges().listen((u) {
      if (u?.uid != _uid || u?.emailVerified != true) {
        _service.clear();
        if (mounted) {
          setState(() {
            _items.clear();
            _ended = true;
          });
        }
      }
    });
    _load();
  }

  @override
  void dispose() {
    _session.cancel();
    _service.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false, bool authorize = false}) async {
    if (_busy || _ended) return;
    setState(() {
      _busy = true;
      _error = null;
      if (reset) {
        _items.clear();
        _page = 1;
        _next = true;
      }
    });
    try {
      if (authorize) await _service.authorizePrivate();
      final result = await _service.page(widget.username, _page);
      if (!mounted || _ended) return;
      setState(() {
        _items.addAll(
          result.items.where(
            (r) =>
                !_items.any((i) => i.url == r.url) &&
                (!widget.picker || !r.isPrivate),
          ),
        );
        _next = result.hasNext;
        _page++;
      });
    } catch (_) {
      if (mounted && !_ended) {
        setState(
          () => _error = authorize
              ? 'Could not authorize GitHub. Link your GitHub account in Profile, then try again.'
              : 'Unable to load repositories. Check your GitHub username or try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _authorize() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Show private repositories?'),
        content: const Text(
          'GitHub OAuth requires the broad repo permission, which also permits write access. DevSync only reads repository metadata, keeps the access token in memory, and does not publish private repositories or send them to AI. You can revoke access in GitHub settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Authorize GitHub'),
          ),
        ],
      ),
    );
    if (mounted && yes == true) await _load(reset: true, authorize: true);
  }

  @override
  Widget build(BuildContext context) {
    final visible = _items
        .where(
          (r) => '${r.name} ${r.language}'.toLowerCase().contains(
            _query.toLowerCase(),
          ),
        )
        .toList();
    return Scaffold(
      appBar: DevSyncAppBar(
        title: Text(
          widget.picker
              ? 'Choose a repository'
              : widget.publicOnly
              ? 'Public repositories'
              : 'My repositories',
        ),
      ),
      body: _ended
          ? const Center(child: Text('Session ended.'))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            widget.picker
                                ? 'Only public repositories can be imported into a shared DevSync project.'
                                : widget.publicOnly
                                ? 'Public repositories from this developer’s GitHub profile.'
                                : 'Your repository library. Private repositories are visible only to you in this session.',
                          ),
                          if (!widget.picker &&
                              !widget.publicOnly &&
                              !_service.authorized)
                            OutlinedButton.icon(
                              onPressed: _busy ? null : _authorize,
                              icon: const Icon(Icons.lock_outline),
                              label: const Text('Include private repositories'),
                            ),
                          if (!widget.picker &&
                              !widget.publicOnly &&
                              _service.authorized)
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () {
                                      _service.clear();
                                      _load(reset: true);
                                    },
                              child: const Text('Hide private repositories'),
                            ),
                          const SizedBox(height: 8),
                          TextField(
                            onChanged: (v) => setState(() => _query = v),
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.search),
                              hintText: 'Search loaded repositories',
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_busy) const LinearProgressIndicator(),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          if (visible.isEmpty && !_busy && _error == null)
                            const Padding(
                              padding: EdgeInsets.all(20),
                              child: Text('No matching repositories.'),
                            ),
                          for (final r in visible)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Card(
                                child: ListTile(
                                  leading: Icon(
                                    r.isPrivate
                                        ? Icons.lock_outline
                                        : Icons.code,
                                  ),
                                  title: Text(r.name),
                                  subtitle: Text(
                                    [
                                      r.language,
                                      r.isPrivate ? 'Private' : 'Public',
                                      r.description,
                                    ].where((s) => s.isNotEmpty).join(' · '),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: Icon(
                                    widget.picker
                                        ? Icons.add_circle_outline
                                        : Icons.open_in_new,
                                  ),
                                  onTap: () async {
                                    if (_ended ||
                                        FirebaseAuth
                                                .instance
                                                .currentUser
                                                ?.uid !=
                                            _uid) {
                                      return;
                                    }
                                    if (widget.picker) {
                                      if (!r.isPrivate) {
                                        Navigator.pop(context, r);
                                      }
                                    } else {
                                      try {
                                        final ok = await launchUrl(
                                          Uri.parse(r.url),
                                          mode: LaunchMode.externalApplication,
                                        );
                                        if (!ok && context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Unable to open GitHub.',
                                                  ),
                                                ),
                                              );
                                        }
                                      } catch (_) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Unable to open GitHub.',
                                                  ),
                                                ),
                                              );
                                        }
                                      }
                                    }
                                  },
                                ),
                              ),
                            ),
                          if (_next || _error != null)
                            OutlinedButton(
                              onPressed: _busy ? null : () => _load(),
                              child: Text(
                                _error != null
                                    ? 'Retry'
                                    : 'Load more repositories',
                              ),
                            ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
