import 'package:flutter/material.dart';

class MessagePage extends StatelessWidget {
  const MessagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final messages = [
      {'from': 'Support', 'message': 'Hi, how can we help you today?'},
      {'from': 'Trainer', 'message': 'Your session starts at 3 PM.'},
      {'from': 'Admin', 'message': 'Reminder: complete your feedback.'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Messages"),
        backgroundColor: Colors.green,
      ),
      body: ListView.builder(
        itemCount: messages.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          return ListTile(
            leading: const Icon(Icons.message, color: Colors.green),
            title: Text(messages[index]['from']!),
            subtitle: Text(messages[index]['message']!),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: messages[index]['from']!),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ChatScreen extends StatelessWidget {
  final String name;
  const ChatScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Chat with $name"),
        backgroundColor: Colors.green,
      ),
      body: const Center(
        child: Text("Chat interface coming soon..."),
      ),
    );
  }
}
