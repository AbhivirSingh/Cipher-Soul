import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../data/diary_model.dart';
import '../logic/diary_provider.dart';
import 'audio_player_screen.dart';
import 'audio_recorder_screen.dart';
import 'diary_view_screen.dart';
import 'new_entry_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Vault',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_outline),
            onPressed: () {
              // TODO: Implement lock/sign-out mechanism to require biometric re-authentication
            },
            tooltip: 'Lock Vault',
          ),
        ],
      ),
      body: Consumer<DiaryProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF10B981)),
            );
          }

          if (provider.entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[600]),
                  const SizedBox(height: 16),
                  Text(
                    'Your vault is empty',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            itemCount: provider.entries.length,
            itemBuilder: (context, index) {
              final entry = provider.entries[index];
              return InkWell(
                onTap: () => _showPasswordPrompt(context, entry, provider),
                borderRadius: BorderRadius.circular(20),
                child: _DiaryMessageBubble(entry: entry),
              );
            },
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'audio_fab',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AudioRecorderScreen(),
                ),
              );
            },
            backgroundColor: theme.colorScheme.secondary,
            foregroundColor: Colors.white,
            mini: true,
            child: const Icon(Icons.mic),
          ),
          const SizedBox(height: 16),
          FloatingActionButton.extended(
            heroTag: 'text_fab',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NewEntryScreen()),
              );
            },
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.edit),
            label: const Text(
              'New Entry',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showPasswordPrompt(
    BuildContext context,
    DiaryModel entry,
    DiaryProvider provider,
  ) async {
    final passwordController = TextEditingController();
    bool isDecrypting = false;
    String? errorMessage;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Locked Entry'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Enter your Chat Password to decrypt this entry.'),
                  const SizedBox(height: 16),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: 'Password',
                      prefixIcon: const Icon(Icons.key),
                      errorText: errorMessage,
                    ),
                  ),
                  if (isDecrypting) ...[
                    const SizedBox(height: 16),
                    const CircularProgressIndicator(color: Color(0xFF10B981)),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isDecrypting ? null : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isDecrypting
                      ? null
                      : () async {
                          setState(() {
                            isDecrypting = true;
                            errorMessage = null;
                          });

                          try {
                            if (entry.isAudio) {
                              final decodedBytes = await provider
                                  .decryptAudioEntry(
                                    entry,
                                    passwordController.text.trim(),
                                  );
                              if (context.mounted) {
                                Navigator.pop(context); // Close dialog
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AudioPlayerScreen(
                                      audioBytes: decodedBytes,
                                      date: entry.createdAt,
                                    ),
                                  ),
                                );
                              }
                            } else {
                              final decryptedText = await provider.decryptEntry(
                                entry,
                                passwordController.text.trim(),
                              );

                              if (context.mounted) {
                                Navigator.pop(context); // Close dialog
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DiaryViewScreen(
                                      decryptedText: decryptedText,
                                      date: entry.createdAt,
                                    ),
                                  ),
                                );
                              }
                            }
                          } catch (e) {
                            setState(() {
                              errorMessage = 'Incorrect Password. Try again.';
                              isDecrypting = false;
                            });
                          }
                        },
                  child: const Text('Unlock'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _DiaryMessageBubble extends StatelessWidget {
  final DiaryModel entry;

  const _DiaryMessageBubble({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = entry.createdAt;
    final isToday =
        DateTime.now().difference(date).inDays == 0 &&
        DateTime.now().day == date.day;

    // Format Date: e.g. "October 24, 2025" or "Today"
    final dateFormatted = isToday
        ? 'Today'
        : DateFormat('MMMM d, yyyy').format(date);
    // Format Time: e.g. "04:30 PM"
    final timeFormatted = DateFormat('hh:mm a').format(date);

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(
          bottom: 24,
          left: 48,
        ), // Indent to look like user message
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(4), // Pointing right like a chat
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                dateFormatted,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    timeFormatted,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[400],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Simulated encrypted payload row
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    entry.isAudio ? Icons.mic : Icons.lock_outline,
                    size: 14,
                    color: entry.isAudio ? Colors.redAccent : Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    entry.isAudio ? 'Audio Memory' : 'Encrypted Entry',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: entry.isAudio
                          ? Colors.grey[400]
                          : Colors.grey[600],
                      letterSpacing: 0.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
