import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();
  List<Map<String, String>> messages = [];

  void sendMessage(String msg) {
    if (msg.trim().isEmpty) return;

    final time = DateFormat('hh:mm a').format(DateTime.now());

    setState(() {
      messages.add({"user": msg, "time": time});
    });

    scrollToBottom();

    String reply = getReply(msg);

    Future.delayed(const Duration(milliseconds: 500), () {
      final botTime = DateFormat('hh:mm a').format(DateTime.now());
      setState(() {
        messages.add({"bot": reply, "time": botTime});
      });
      scrollToBottom();
    });

    controller.clear();
  }

  void scrollToBottom() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent + 70,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  String getReply(String msg) {
    msg = msg.toLowerCase();

    if (msg.contains("hello") || msg.contains("hi")) {
      return "Hello 👋 Welcome to Mini Store!";
    } else if (msg.contains("phone") ||
        msg.contains("mobile") ||
        msg.contains("smartphone")) {
      return "We have latest smartphones 📱 with great discounts!";
    } else if (msg.contains("laptop") || msg.contains("computer")) {
      return "Check our laptop section 💻 for best deals!";
    } else if (msg.contains("shoes") || msg.contains("footwear")) {
      return "We have stylish shoes 👟 available!";
    } else if (msg.contains("headphone") || msg.contains("earphone")) {
      return "Check out our headphones 🎧 with amazing sound quality!";
    } else if (msg.contains("order") || msg.contains("track")) {
      return "You can track your order in the Orders section 📦";
    } else if (msg.contains("price") || msg.contains("cost")) {
      return "Prices are available on product pages 💰";
    } else if (msg.contains("help")) {
      return "You can ask me about products, orders, or prices 😊";
    } else {
      return "Sorry 😅 I didn’t understand. Try asking like:\n• Show phones\n• Laptop price\n• Track order";
    }
  }

  Widget buildMessage(Map<String, String> msg, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        decoration: BoxDecoration(
          color: isUser ? Colors.blue[100] : Colors.grey[300],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(isUser ? 15 : 0),
            bottomRight: Radius.circular(isUser ? 0 : 15),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(msg[isUser ? "user" : "bot"]!, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 5),
            Text(
              msg["time"] ?? "",
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chat Support"),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                return buildMessage(msg, msg.containsKey("user"));
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      hintText: "Ask something...",
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onSubmitted: sendMessage,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: () => sendMessage(controller.text),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}