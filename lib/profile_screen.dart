import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();

  final user = FirebaseAuth.instance.currentUser;

  final DatabaseReference dbRef = FirebaseDatabase(
    databaseURL:
        "https://mini-store-779ad-default-rtdb.asia-southeast1.firebasedatabase.app/",
  ).ref();

  bool isEditing = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  void loadProfile() async {
    if (user == null) return;

    final snapshot = await dbRef.child("users").child(user!.uid).get();

    if (snapshot.exists && snapshot.value != null) {
      var data = Map<String, dynamic>.from(snapshot.value as Map);
      nameController.text = data["name"] ?? "";
      emailController.text = data["email"] ?? user!.email ?? "";
      phoneController.text = data["phone"] ?? "";
      addressController.text = data["address"] ?? "";
    } else {
      emailController.text = user!.email ?? "";
    }

    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  void saveProfile() async {
    if (user == null) return;

    await dbRef.child("users").child(user!.uid).update({
      "name": nameController.text.trim(),
      "email": emailController.text.trim(),
      "phone": phoneController.text.trim(),
      "address": addressController.text.trim(),
    });

    if (!mounted) return;
    setState(() {
      isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile Saved ✅")),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Widget buildField(String label, TextEditingController controller,
      {bool readOnly = false, TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        readOnly: readOnly || !isEditing,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: readOnly || !isEditing ? Colors.grey[200] : Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile 👤"),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.close : Icons.edit),
            onPressed: () {
              setState(() {
                isEditing = !isEditing;
              });
            },
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 40,
                      child: Icon(Icons.person, size: 40),
                    ),
                    const SizedBox(height: 20),
                    buildField("Name", nameController),
                    buildField("Email", emailController, readOnly: true),
                    buildField("Mobile Number", phoneController,
                        type: TextInputType.phone),
                    buildField("Address", addressController),
                    const SizedBox(height: 20),
                    if (isEditing)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: saveProfile,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding: const EdgeInsets.all(15)),
                          child: const Text("Save"),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}