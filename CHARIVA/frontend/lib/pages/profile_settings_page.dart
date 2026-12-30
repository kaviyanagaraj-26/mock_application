import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import '../services/connectivity_service.dart';
import 'quiz_page.dart';
import 'saved_collection_page.dart';

class ProfileSettingsPage extends StatefulWidget {
  final bool embedded;
  final VoidCallback? onOpenSaved;

  const ProfileSettingsPage({super.key, this.embedded = false, this.onOpenSaved});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  final _app = AppState.instance;
  late final TextEditingController _backendUrlController;
  String _syncResult = '';
  String _appVersion = '1.0.0';
  String _buildNumber = '1';
  String _packageName = 'com.chariva.chariva';
  String _deviceAndroidVersion = 'Android 7.0+';

  @override
  void initState() {
    super.initState();
    _backendUrlController = TextEditingController(text: _app.backendUrl);
    _loadVersionInfo();
  }

  Future<void> _loadVersionInfo() async {
    var version = '1.0.0';
    var build = '1';
    var pkg = 'com.chariva.chariva';
    var androidVersion = 'Android 7.0+';
    try {
      final info = await PackageInfo.fromPlatform();
      if (info.version.isNotEmpty) version = info.version;
      if (info.buildNumber.isNotEmpty) build = info.buildNumber;
      if (info.packageName.isNotEmpty) pkg = info.packageName;
    } catch (_) {}
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        androidVersion = 'Android ${androidInfo.version.release} (API ${androidInfo.version.sdkInt})';
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _appVersion = version;
      _buildNumber = build;
      _packageName = pkg;
      _deviceAndroidVersion = androidVersion;
    });
  }

  @override
  void dispose() {
    _backendUrlController.dispose();
    super.dispose();
  }

  Future<void> _runBackendSync() async {
    FocusScope.of(context).unfocus();
    try {
      final msg = await _app.syncBackendNow();
      if (!mounted) return;
      setState(() => _syncResult = msg);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      const msg = 'Backend unreachable — local data preserved';
      setState(() => _syncResult = msg);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(msg)));
    }
  }

  Future<void> _pullServerPrefs() async {
    final delegate = _app.syncDelegate;
    if (delegate == null) return;
    try {
      final msg = await delegate.pullPreferences();
      if (!mounted) return;
      setState(() => _syncResult = msg);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not load server preferences')));
    }
  }

  void _applyBackendUrl() {
    _app.setBackendUrl(_backendUrlController.text);
    FocusScope.of(context).unfocus();
    setState(() => _syncResult = 'Server URL updated: ${_app.effectiveBackendUrl}');
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Server URL saved')));
  }

  Future<void> _editName(BuildContext context) async {
    final controller = TextEditingController(text: _app.guestName);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Guest Name'),
        content: TextField(
          key: const Key('guestNameField'),
          controller: controller,
          autofocus: true,
          maxLength: 30,
          decoration: const InputDecoration(hintText: 'Enter your name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            key: const Key('guestNameSaveButton'),
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newName != null && newName.trim().isNotEmpty) {
      _app.setGuestName(newName);
    }
  }

  void _openSaved(BuildContext context) {
    if (widget.onOpenSaved != null) {
      if (!widget.embedded) Navigator.pop(context);
      widget.onOpenSaved!();
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const SavedCollectionPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = ListenableBuilder(
      listenable: _app,
      builder: (context, _) {
        final recentChars = _app.recentIds
            .map((id) => characters.where((c) => c.id == id).firstOrNull)
            .whereType<StoryCharacter>()
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Guest Profile Card
            Card(
              elevation: 1.5,
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: const Color(0xFF8B3A2E),
                          child: Text(
                            _app.guestName.isNotEmpty ? _app.guestName[0].toUpperCase() : 'G',
                            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_app.guestName, key: const Key('guestProfileName'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Color(0xFF3B1F1A))),
                              const Text('Guest Profile  •  No login required', style: TextStyle(fontSize: 12, color: Colors.black54)),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit guest name',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _editName(context),
                        ),
                      ],
                    ),
                    const Divider(height: 22),
                    Row(
                      children: [
                        Expanded(child: _stat('${_app.favorites.length}', 'Favourites')),
                        Expanded(child: _stat('${_app.bookmarkedCharacters.length}', 'Bookmarks')),
                        Expanded(child: _stat('${_app.bookmarkedStories.length}', 'Stories')),
                        Expanded(child: _stat('${_app.quizzesTaken}', 'Quizzes')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. App Preferences
            _sectionCard(
              title: 'App Preferences',
              icon: Icons.tune,
              children: [
                SwitchListTile(
                  key: const Key('prefDarkMode'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Dark Theme'),
                  subtitle: const Text('Switch between sandalwood cream and dark mode', style: TextStyle(fontSize: 12)),
                  value: _app.darkMode,
                  activeThumbColor: const Color(0xFF8B3A2E),
                  onChanged: _app.setDarkMode,
                ),
                SwitchListTile(
                  key: const Key('prefNotifications'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Story Notifications'),
                  subtitle: const Text('Daily traditional story reminders', style: TextStyle(fontSize: 12)),
                  value: _app.notificationsEnabled,
                  activeThumbColor: const Color(0xFF8B3A2E),
                  onChanged: _app.setNotificationsEnabled,
                ),
                SwitchListTile(
                  key: const Key('prefCompactCards'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Compact Cards'),
                  subtitle: const Text('Show more characters on screen', style: TextStyle(fontSize: 12)),
                  value: _app.compactCards,
                  activeThumbColor: const Color(0xFF8B3A2E),
                  onChanged: _app.setCompactCards,
                ),
                ListenableBuilder(
                  listenable: ConnectivityService.instance,
                  builder: (context, _) => SwitchListTile(
                    key: const Key('prefManualOffline'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Work Offline'),
                    subtitle: const Text('Use only saved stories and cached data on this device', style: TextStyle(fontSize: 12)),
                    value: ConnectivityService.instance.manualOffline,
                    activeThumbColor: const Color(0xFF8B3A2E),
                    onChanged: ConnectivityService.instance.setManualOffline,
                  ),
                ),
                const SizedBox(height: 6),
                Text('Text Size: ${(_app.fontScale * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Slider(
                  key: const Key('prefFontScale'),
                  value: _app.fontScale,
                  min: 0.9,
                  max: 1.3,
                  divisions: 4,
                  label: '${(_app.fontScale * 100).round()}%',
                  activeColor: const Color(0xFF8B3A2E),
                  onChanged: _app.setFontScale,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Expanded(child: Text('Preferred Language', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
                    DropdownButton<String>(
                      key: const Key('prefLanguage'),
                      value: _app.language,
                      underline: const SizedBox.shrink(),
                      items: const ['English', 'Hindi', 'Tamil', 'Telugu', 'Bengali']
                          .map((l) => DropdownMenuItem(value: l, child: Text(l, style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (v) { if (v != null) _app.setLanguage(v); },
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    key: const Key('resetPrefsButton'),
                    onPressed: _app.resetPreferences,
                    icon: const Icon(Icons.restart_alt, size: 18),
                    label: const Text('Reset Preferences', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Backend REST API Server Card
            _sectionCard(
              title: 'Backend Server (C++ REST API)',
              icon: Icons.cloud_sync_outlined,
              children: [
                Row(
                  children: [
                    Icon(
                      _app.backendConnected ? Icons.cloud_done : Icons.cloud_off,
                      size: 20,
                      color: _app.backendConnected ? Colors.green.shade700 : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _app.backendSyncing
                            ? 'Syncing with backend...'
                            : (_app.backendConnected ? 'Backend Connected' : _app.backendStatusMessage),
                        key: const Key('backendStatusText'),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.black87),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Active URL: ${_app.effectiveBackendUrl}',
                  key: const Key('backendActiveUrlText'),
                  style: const TextStyle(fontSize: 11.5, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                Text(
                  'Server characters: ${_app.serverCharacterCount} | Server quiz scores: ${_app.serverQuizScores.length}',
                  key: const Key('backendServerCountsText'),
                  style: const TextStyle(fontSize: 11.5, color: Colors.black54),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('backendUrlField'),
                  controller: _backendUrlController,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Backend Base URL (blank = auto)',
                    hintText: 'http://127.0.0.1:8081',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      key: const Key('backendUrlSaveButton'),
                      onPressed: _applyBackendUrl,
                      child: const Text('Save URL', style: TextStyle(fontSize: 12)),
                    ),
                    FilledButton.icon(
                      key: const Key('backendSyncNowButton'),
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF8B3A2E)),
                      onPressed: _app.backendSyncing ? null : _runBackendSync,
                      icon: const Icon(Icons.sync, size: 16),
                      label: const Text('Sync Now', style: TextStyle(fontSize: 12)),
                    ),
                    TextButton(
                      key: const Key('backendPullPrefsButton'),
                      onPressed: _pullServerPrefs,
                      child: const Text('Load Server Prefs', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                if (_syncResult.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    _syncResult,
                    key: const Key('backendSyncResultText'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // 3. Saved Activities
            _sectionCard(
              title: 'Saved Activities',
              icon: Icons.history,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('openSavedFromSettings'),
                        onPressed: () => _openSaved(context),
                        icon: const Icon(Icons.collections_bookmark_outlined, size: 18),
                        label: Text('Saved Collection (${_app.favorites.length + _app.bookmarkedCharacters.length + _app.bookmarkedStories.length})', style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                    if (_app.recentIds.isNotEmpty)
                      TextButton(
                        onPressed: _app.clearRecentActivity,
                        child: const Text('Clear Recent', style: TextStyle(fontSize: 11)),
                      ),
                  ],
                ),
                if (recentChars.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Align(alignment: Alignment.centerLeft, child: Text('Recently Viewed', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54))),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: recentChars.map((c) => Chip(
                      avatar: CircleAvatar(backgroundColor: c.color, radius: 8, child: Text(c.name[0], style: const TextStyle(fontSize: 9, color: Colors.white))),
                      label: Text(c.name, style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                    )).toList(),
                  ),
                ],
                const Divider(height: 20),
                Row(
                  children: [
                    const Expanded(child: Text('Activity Log', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54))),
                    if (_app.activityLog.isNotEmpty)
                      TextButton(
                        onPressed: _app.clearActivityLog,
                        child: const Text('Clear Log', style: TextStyle(fontSize: 11)),
                      ),
                  ],
                ),
                if (_app.activityLog.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Text('Your recent actions (favourites, bookmarks, quizzes) will appear here.', style: TextStyle(fontSize: 12, color: Colors.black45)),
                  )
                else
                  ..._app.activityLog.take(6).map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(e, style: const TextStyle(fontSize: 12.5, color: Colors.black87)),
                      )),
              ],
            ),
            const SizedBox(height: 16),

            // 4. Quiz History
            _sectionCard(
              title: 'Quiz History',
              icon: Icons.emoji_events_outlined,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _app.quizzesTaken == 0
                            ? 'No quizzes completed yet.'
                            : 'Attempts: ${_app.quizzesTaken}  •  Best Score: ${_app.bestQuizPercent.round()}%',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (_app.quizHistory.isNotEmpty)
                      TextButton(
                        onPressed: _app.clearQuizHistory,
                        child: const Text('Clear', style: TextStyle(fontSize: 11)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                ..._app.quizHistory.take(10).map((q) {
                  final s = (q['score'] as num?)?.toInt() ?? 0;
                  final t = (q['total'] as num?)?.toInt() ?? 1;
                  final pct = t == 0 ? 0 : (s * 100 ~/ t);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(color: const Color(0xFFFFF8F3), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFEFE3D8))),
                    child: Row(
                      children: [
                        Icon(Icons.quiz_outlined, size: 18, color: pct >= 60 ? const Color(0xFF1B8A4B) : const Color(0xFFD97706)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${q['category']} Quiz', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                              Text('${q['time']}', style: const TextStyle(fontSize: 10.5, color: Colors.black45)),
                            ],
                          ),
                        ),
                        Text('$s / $t ($pct%)', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Color(0xFF8B3A2E))),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF8B3A2E)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizPage(
                            onQuizDetailedResult: (cat, s, t, ans, qs) => _app.recordQuizResult(cat, s, t, answers: ans, asked: qs),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text('Take a Quiz'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _sectionCard(
              title: 'About & App Version',
              icon: Icons.info_outline,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset('assets/branding/chariva_icon.png', width: 54, height: 54),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('CHARIVA', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF8B3A2E))),
                          Text('Timeless Stories of Bharat & the World', style: TextStyle(fontSize: 11.5, color: Colors.black54)),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    const Text('App Version', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.black54)),
                    const Spacer(),
                    Text('$_appVersion (Build $_buildNumber)', key: const Key('appVersionValue'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF3B1F1A))),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Text('Package', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.black54)),
                    const Spacer(),
                    Text(_packageName, key: const Key('appPackageValue'), style: const TextStyle(fontSize: 12, color: Colors.black87)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Text('Android Version', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.black54)),
                    const Spacer(),
                    Flexible(child: Text(_deviceAndroidVersion, key: const Key('deviceAndroidVersionText'), textAlign: TextAlign.right, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF3B1F1A)))),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Min Android 7.0 (API 24) • Target Android 16 (API 36)',
                  key: Key('androidCompatibilityText'),
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF8B3A2E)),
                ),
              ],
            ),
          ],
          ),
        );
      },
    );

    if (widget.embedded) {
      return ColoredBox(color: const Color(0xFFFFF8F3), child: SafeArea(child: body));
    }
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B3A2E),
        foregroundColor: Colors.white,
        title: const Text('Guest Profile & Settings', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(child: body),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF8B3A2E))),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ],
    );
  }

  Widget _sectionCard({required String title, required IconData icon, required List<Widget> children}) {
    return Card(
      elevation: 1.2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: const Color(0xFF8B3A2E)),
                const SizedBox(width: 8),
                Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF3B1F1A)))),
              ],
            ),
            const Divider(height: 18),
            ...children,
          ],
        ),
      ),
    );
  }
}
