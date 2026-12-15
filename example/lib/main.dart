import 'package:app_install_info/app_install_info.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  AppInstallInfo? _info;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInstallInfo();
  }

  void _loadInstallInfo() {
    try {
      setState(() {
        _info = AppInstallInfo.get();
        _error = null;
      });
    } on AppInstallInfoException catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppInstallInfo? info = _info;

    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('app_install_info example')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: _error != null
              ? Text('Error: $_error')
              : info == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  children: [
                    ListTile(
                      title: const Text('Install Date'),
                      subtitle: Text(info.installDate.toIso8601String()),
                    ),
                    ListTile(
                      title: const Text('Last Update Date'),
                      subtitle: Text(info.lastUpdateDate.toIso8601String()),
                    ),
                    ListTile(
                      title: const Text('Install Source'),
                      subtitle: Text(info.installSource.name),
                    ),
                    ListTile(
                      title: const Text('Installer Package'),
                      subtitle: Text(info.installerPackageName ?? 'N/A'),
                    ),
                    ListTile(
                      title: const Text('Install Age'),
                      subtitle: Text('${info.installAge().inDays} days'),
                    ),
                    ListTile(
                      title: const Text('Official Store'),
                      subtitle: Text('${info.isFromOfficialStore}'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
