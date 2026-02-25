import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'auth_gate.dart';

class DiaryViewScreen extends StatefulWidget {
  final String decryptedText;
  final DateTime date;

  const DiaryViewScreen({
    super.key,
    required this.decryptedText,
    required this.date,
  });

  @override
  State<DiaryViewScreen> createState() => _DiaryViewScreenState();
}

class _DiaryViewScreenState extends State<DiaryViewScreen>
    with WidgetsBindingObserver {
  String? _displayText;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Move decrypted text to mutable state so we can destroy it
    _displayText = widget.decryptedText;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Explicitly wipe the text from memory on standard pop
    _displayText = null;
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _lockAndEvict();
    }
  }

  void _lockAndEvict() {
    // 1. Destroy in-memory decrypted content immediately
    setState(() {
      _displayText = null;
    });

    // 2. Force navigation back to the root AuthGate, clearing the stack
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AuthGate()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormatted = DateFormat('MMMM d, yyyy').format(widget.date);
    final timeFormatted = DateFormat('hh:mm a').format(widget.date);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal Entry'),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_outline),
            tooltip: 'Lock Entry',
            onPressed: () {
              Navigator.pop(context); // Standard exit
            },
          ),
        ],
      ),
      body: _displayText == null
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF10B981),
              ), // Wiped
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateFormatted,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        timeFormatted,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Divider(color: Colors.white10),
                  const SizedBox(height: 32),
                  Text(
                    _displayText!,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      height: 1.8, // Journal-like readable line height
                      fontSize: 18,
                      color: Colors.grey[200],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
