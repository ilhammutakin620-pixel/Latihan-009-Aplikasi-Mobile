import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:login_firebase/fcm_token_card.dart';
import 'login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Mahasiswa'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MyLogin()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: colorScheme.primaryContainer,
                          child: Icon(
                            Icons.person_rounded,
                            size: 48,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Selamat Datang!',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.green.shade300),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle, size: 16, color: Colors.green.shade700),
                              const SizedBox(width: 6),
                              Text(
                                'Status: Terautentikasi (Firebase)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.email_outlined),
                          title: const Text('Email Akun'),
                          subtitle: Text(user?.email ?? 'Tidak ada email'),
                        ),
                        ListTile(
                          leading: const Icon(Icons.fingerprint_rounded),
                          title: const Text('Firebase UID'),
                          subtitle: Text(
                            user?.uid ?? '-',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () async {
                            await FirebaseAuth.instance.signOut();
                            if (!context.mounted) return;
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const MyLogin()),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.red.shade700,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.logout),
                          label: const Text('Keluar (Sign Out)'),
                        ),
                      ],
                    ),
                  ),
                ),

                
                const SizedBox(height: 16),
                const FcmTokenCard(),
                const SizedBox(height: 16),
                const _TopicSubscriptionCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopicSubscriptionCard extends StatefulWidget {
  const _TopicSubscriptionCard();

  @override
  State<_TopicSubscriptionCard> createState() => _TopicSubscriptionCardState();
}

class _TopicSubscriptionCardState extends State<_TopicSubscriptionCard> {
  bool _isSubscribed = true;
  bool _isLoading = false;

  Future<void> _setSubscription(bool subscribe) async {
    setState(() => _isLoading = true);
    try {
      if (subscribe) {
        await FirebaseMessaging.instance.subscribeToTopic('kelas');
      } else {
        await FirebaseMessaging.instance.unsubscribeFromTopic('kelas');
      }
      if (!mounted) return;
      setState(() => _isSubscribed = subscribe);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            subscribe
                ? 'Berhasil subscribe ke topic "kelas"'
                : 'Berhasil unsubscribe dari topic "kelas"',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah topic: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Langganan Topic: "kelas"',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              _isSubscribed
                  ? 'Status: Terdaftar (Subscribed)'
                  : 'Status: Tidak Terdaftar (Unsubscribed)',
              style: TextStyle(
                color: _isSubscribed ? Colors.green.shade700 : Colors.red.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isLoading || _isSubscribed
                        ? null
                        : () => _setSubscription(true),
                    icon: const Icon(Icons.notifications_active),
                    label: const Text('Subscribe'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isLoading || !_isSubscribed
                        ? null
                        : () => _setSubscription(false),
                    icon: const Icon(Icons.notifications_off),
                    label: const Text('Unsubscribe'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}