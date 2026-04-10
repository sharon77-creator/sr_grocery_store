import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SuggestionScreen extends StatefulWidget {
  const SuggestionScreen({super.key});

  @override
  State<SuggestionScreen> createState() => _SuggestionScreenState();
}

class _SuggestionScreenState extends State<SuggestionScreen> {

  final TextEditingController messageController = TextEditingController();

  String type = "Product Request";

  Future<void> submitSuggestion() async {

    if(messageController.text.isEmpty) return;

    var user = FirebaseAuth.instance.currentUser;

    await FirebaseFirestore.instance.collection('suggestions').add({

      "userId": user!.uid,
      "userEmail": user.email,
      "type": type,
      "message": messageController.text,
      "timestamp": Timestamp.now()

    });

    messageController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Suggestion Sent Successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Suggestions / Bulk Order"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(

          children: [

            const Text(
              "Send us your suggestion or bulk order request",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField(
              value: type,
              items: const [

                DropdownMenuItem(
                    value: "Product Request",
                    child: Text("Product Request")
                ),

                DropdownMenuItem(
                    value: "Bulk Order",
                    child: Text("Bulk Order")
                ),

                DropdownMenuItem(
                    value: "Feedback",
                    child: Text("Feedback")
                ),

              ],
              onChanged: (value){
                setState(() {
                  type = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: "Suggestion Type",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: messageController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: "Enter your message",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(

                onPressed: submitSuggestion,

                child: const Text("Submit"),

              ),
            )

          ],
        ),
      ),
    );
  }
}