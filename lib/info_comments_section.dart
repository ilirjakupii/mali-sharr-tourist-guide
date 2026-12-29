import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'app_text.dart';

const _commentsForest = Color(0xFF174C3B);

class InfoCommentsSection extends StatefulWidget {
  const InfoCommentsSection({super.key, required this.onSignIn});
  final VoidCallback onSignIn;

  @override
  State<InfoCommentsSection> createState() => _InfoCommentsSectionState();
}

class _InfoCommentsSectionState extends State<InfoCommentsSection> {
  final _comment = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send(User user) async {
    final value = _comment.text.trim();
    if (value.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await FirebaseFirestore.instance.collection('comments').add({
        'uid': user.uid,
        'name': (user.displayName ?? '').trim().isEmpty
            ? AppText.tr('Përdorues', 'User', 'Корисник')
            : user.displayName!.trim(),
        'text': value,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _comment.clear();
    } on FirebaseException catch (e) {
      _show(AppText.tr(
        'Komenti nuk u dërgua. Kontrollo rregullat e Firebase.',
        'Comment could not be sent. Check Firebase rules.',
        'Коментарот не беше испратен. Проверете ги Firebase правилата.',
      ) + ' (' + e.code + ')');
    } catch (_) {
      _show(AppText.tr('Ndodhi një gabim gjatë dërgimit.', 'Something went wrong while sending.', 'Настана грешка при испраќањето.'));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _show(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String _date(dynamic value) {
    if (value is! Timestamp) return '';
    final date = value.toDate().toLocal();
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d.$m.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, authSnapshot) {
        final user = authSnapshot.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppText.tr('Komentet e vizitorëve', 'Visitor comments', 'Коментари од посетители'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: _commentsForest)),
            const SizedBox(height: 9),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: user == null
                    ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(AppText.tr(
                          'Për të shkruar koment, duhet të hysh në llogarinë tënde.',
                          'You must sign in to your account to write a comment.',
                          'За да напишете коментар, мора да се најавите на вашата сметка.')),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: widget.onSignIn,
                          icon: const Icon(Icons.login),
                          label: Text(AppText.tr('Hyr në llogari', 'Sign in', 'Најави се')),
                        ),
                      ])
                    : Column(children: [
                        TextField(
                          controller: _comment,
                          minLines: 2,
                          maxLines: 4,
                          maxLength: 1000,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: AppText.tr('Shkruaj komentin tënd...', 'Write your comment...', 'Напишете коментар...'),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: _sending ? null : () => _send(user),
                            icon: _sending
                                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.send, size: 17),
                            label: Text(AppText.tr('Dërgo komentin', 'Post comment', 'Објави коментар')),
                          ),
                        ),
                      ]),
              ),
            ),
            const SizedBox(height: 8),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('comments')
                  .orderBy('createdAt', descending: true).limit(100).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(AppText.tr(
                      'Komentet nuk mund të ngarkohen. Kontrollo Firestore Rules.',
                      'Comments could not be loaded. Check Firestore Rules.',
                      'Коментарите не може да се вчитаат. Проверете ги Firestore Rules.')),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(AppText.tr(
                      'Ende nuk ka komente. Bëhu i pari që komenton!',
                      'There are no comments yet. Be the first to comment!',
                      'Сè уште нема коментари. Бидете првиот што ќе коментира!'),
                      style: const TextStyle(color: Colors.black54)),
                  );
                }
                return Column(children: docs.map((doc) {
                  final data = doc.data();
                  final name = (data['name'] as String?) ?? AppText.tr('Përdorues', 'User', 'Корисник');
                  final text = (data['text'] as String?) ?? '';
                  final isMine = user != null && data['uid'] == user.uid;
                  return Card(
                    elevation: 0,
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFE5EFE7),
                        child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
                          style: const TextStyle(color: _commentsForest, fontWeight: FontWeight.bold))),
                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(text, style: const TextStyle(color: Color(0xFF405047), height: 1.4)),
                          const SizedBox(height: 5),
                          Text(_date(data['createdAt']), style: const TextStyle(fontSize: 11, color: Colors.black45)),
                        ]),
                      ),
                      trailing: isMine ? IconButton(
                        tooltip: AppText.tr('Fshi komentin', 'Delete comment', 'Избриши коментар'),
                        icon: const Icon(Icons.delete_outline, color: Colors.black45),
                        onPressed: () async {
                          try { await doc.reference.delete(); }
                          catch (_) { _show(AppText.tr('Komenti nuk u fshi.', 'Comment could not be deleted.', 'Коментарот не беше избришан.')); }
                        },
                      ) : null,
                    ),
                  );
                }).toList());
              },
            ),
          ],
        );
      },
    );
  }
}
