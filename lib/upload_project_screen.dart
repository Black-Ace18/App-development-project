import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_service.dart';

class UploadProjectScreen extends StatefulWidget {
  const UploadProjectScreen({super.key});

  @override
  State<UploadProjectScreen> createState() => _UploadProjectScreenState();
}

class _UploadProjectScreenState extends State<UploadProjectScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();

  bool loading = false;
  String? error;

  String _selectedStatus = "Ideating";
  final List<String> _statusOptions = ["Ideating", "Processing", "Done"];

  Future<void> _submitCase() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => error = "User not logged in");
      return;
    }
    if (_titleController.text.isEmpty || _descriptionController.text.isEmpty) {
      setState(() => error = "Please enter case title and description");
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      await _firebaseService.submitCase(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        userId: user.uid,
        userName: user.email ?? "Unknown",
        status: _selectedStatus,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Case submitted successfully!")),
      );

      _titleController.clear();
      _descriptionController.clear();
      setState(() => _selectedStatus = "Ideating");
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Submit Case")),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple, Colors.pinkAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black26,
                      blurRadius: 12,
                      offset: Offset(0, 6))
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Submit a New Case",
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple),
                  ),
                  const SizedBox(height: 24),

                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                        labelText: "Case Title", prefixIcon: Icon(Icons.title)),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _descriptionController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                        labelText: "Case Description",
                        prefixIcon: Icon(Icons.description)),
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    items: _statusOptions
                        .map((status) => DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() => _selectedStatus = value!);
                    },
                    decoration: const InputDecoration(
                      labelText: "Status",
                      prefixIcon: Icon(Icons.info),
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (error != null)
                    Text(error!, style: const TextStyle(color: Colors.red)),

                  const SizedBox(height: 20),

                  // ★★★ UPDATED BUTTON STYLE BELOW ★★★
                  ElevatedButton(
                    onPressed: loading ? null : _submitCase,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      shadowColor: Colors.black26,
                      elevation: 4,
                    ),
                    child: loading
                        ? const CircularProgressIndicator(color: Colors.blue)
                        : const Text(
                            "Submit Case",
                            style: TextStyle(
                                color: Colors.blue,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
