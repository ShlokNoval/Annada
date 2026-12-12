import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final TextEditingController _descriptionController =
  TextEditingController();

  bool _isLoading = false;

  // 🔥 Submit Post to Firebase
  Future<void> _submitPost() async {
    if (_descriptionController.text.trim().isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      // Get username
      final prefs = await SharedPreferences.getInstance();
      final userName =
          prefs.getString('userName') ?? "Farmer";

      // Save Post in Firestore
      await FirebaseFirestore.instance
          .collection("posts")
          .add({
        "text": _descriptionController.text.trim(),
        "authorId": user.uid,
        "authorName": userName,
        "timestamp": FieldValue.serverTimestamp(),
        "likesCount": 0,
      });

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint("Post error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to post: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Post"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // Description
            TextField(
              controller: _descriptionController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: "What's on your mind? Ask a question or share an update with the community...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Submit Button
            _isLoading
                ? const CircularProgressIndicator()
                : SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submitPost,
                icon: const Icon(Icons.send),
                label:
                const Text("Post"),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  Colors.green,
                  foregroundColor: Colors.white,
                  padding:
                  const EdgeInsets.symmetric(
                      vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)
                  )
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}