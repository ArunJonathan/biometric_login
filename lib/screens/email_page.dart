import 'package:flutter/material.dart';

class EmailPage extends StatelessWidget {
  const EmailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final emails = [
      {
        'subject': 'Welcome to the App!',
        'from': 'support@dgmentor.lk',
        'preview': 'Thanks for signing up. Start learning now!'
      },
      {
        'subject': 'Assignment Reminder',
        'from': 'course@dgmentor.lk',
        'preview': 'Don’t forget to complete your weekly assignment.'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emails'),
        backgroundColor: Colors.green,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: emails.length,
        separatorBuilder: (context, index) => const Divider(),
        itemBuilder: (context, index) {
          final email = emails[index];
          return ListTile(
            leading: const Icon(Icons.email_outlined),
            title: Text(email['subject']!),
            subtitle: Text(email['preview']!),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(email['subject']!),
                  content: Text("From: ${email['from']}\n\n${email['preview']}"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Close"),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
