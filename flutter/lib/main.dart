import 'package:flutter/material.dart';
import 'package:pinvault_cloud/pinvault_cloud.dart';

import 'sample_config.dart';

void main() => runApp(const SampleApp());

/// The pins and the signing keys come from `pinvault_security.json` inside the app, never from here.
final config = PinVaultConfig(
  configApis: const [
    ConfigApiBlock(
      id: SampleConfig.configApiId,
      url: SampleConfig.configApiUrl,
    ),
  ],
  updateIntervalHours: 4,
  vaultFiles: [
    if (SampleConfig.vaultFile.isNotEmpty)
      const VaultFileConfig(
        key: SampleConfig.vaultFile,
        endpoint: 'api/v1/vault/${SampleConfig.vaultFile}',
        configApi: SampleConfig.configApiId,
        accessPolicy: VaultFileAccessPolicy.public,
      ),
  ],
);

/// A request through the pinned client. A server with another key is refused here.
Future<String> sendRequest() async {
  final response = await PinVault.fetch(SampleConfig.requestUrl);
  return 'HTTP ${response.status}';
}

/// Asks the server now. The library also asks every few hours by itself.
Future<String> checkForUpdates() async => switch (await PinVault.updateNow()) {
  UpdateResultUpdated(:final newVersion) => 'Updated to version $newVersion.',
  UpdateResultAlreadyCurrent() =>
    'Up to date (version ${await PinVault.currentVersion()}).',
  UpdateResultFailed(:final reason) => reason,
};

/// Downloads the file if there is a newer one, then reads the copy stored on the phone.
Future<String> readFile() async {
  const key = SampleConfig.vaultFile;
  final result = await PinVault.fetchFile(key);
  final text = await PinVault.loadFile(key);
  if (text != null) {
    return 'Version ${await PinVault.fileVersion(key)}:\n$text';
  }
  return result is VaultFileFailed
      ? result.reason
      : (await PinVault.fileStatus(key)).name;
}

class SampleApp extends StatelessWidget {
  const SampleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PinVault Sample',
    theme: ThemeData(colorSchemeSeed: const Color(0xFF0A6372)),
    darkTheme: ThemeData(
      colorSchemeSeed: const Color(0xFF0A6372),
      brightness: Brightness.dark,
    ),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// Null while PinVault is starting.
  InitResult? _start;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startPinVault();
  }

  Future<void> _startPinVault() async {
    setState(() {
      _start = null;
      _error = null;
    });
    InitResult? result;
    String? error;
    try {
      result = await PinVault.start(config);
      if (result is InitResultReady) {
        // Without this call the update interval above never runs.
        await PinVault.schedulePeriodicUpdates();
      } else if (result is InitResultFailed) {
        error = result.reason;
      }
    } catch (e) {
      error = '$e';
    }
    if (!mounted) return;
    setState(() {
      _start = result;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final start = _start;
    final ready = start is InitResultReady && _error == null;
    return Scaffold(
      appBar: AppBar(title: const Text('PinVault Sample')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              ready
                  ? 'Ready. Pin list version ${start.version}.'
                  : _error != null
                  ? 'PinVault did not start:\n$_error'
                  : 'Starting…',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (_error != null)
            FilledButton(
              onPressed: _startPinVault,
              child: const Text('Start again'),
            ),
          // Fail closed: no request leaves the app until PinVault is ready.
          if (ready) ...[
            const ActionTile(title: 'Send a pinned request', run: sendRequest),
            const ActionTile(title: 'Check for updates', run: checkForUpdates),
            if (SampleConfig.vaultFile.isNotEmpty)
              const ActionTile(title: 'Read the vault file', run: readFile),
          ],
        ],
      ),
    );
  }
}

class ActionTile extends StatefulWidget {
  const ActionTile({super.key, required this.title, required this.run});

  final String title;
  final Future<String> Function() run;

  @override
  State<ActionTile> createState() => _ActionTileState();
}

class _ActionTileState extends State<ActionTile> {
  bool _running = false;
  String _output = '';

  Future<void> _press() async {
    setState(() => _running = true);
    String output;
    try {
      output = await widget.run();
    } catch (error) {
      output = 'Refused: $error';
    }
    if (!mounted) return;
    setState(() {
      _running = false;
      _output = output;
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonal(
          onPressed: _running ? null : _press,
          child: Text(widget.title),
        ),
        const SizedBox(height: 8),
        Semantics(liveRegion: true, child: Text(_output)),
      ],
    ),
  );
}
