import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:async/async.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Profile',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final nameTextEditingCtrl = TextEditingController();
  final emailTextEditingCtrl = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  File? _image;
  final picker = ImagePicker();

  Future getImageFromGallery() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> savePicture() async {
    if (_image != null) {
      try {
        final appDocDir = await getApplicationDocumentsDirectory();
        final newImagePath = '${appDocDir.path}/profile.png';
        await _image!.copy(newImagePath);
        print('File image copied successfully to $newImagePath');
      } catch (e) {
        print('File error copying image: $e');
      }
    } else {
      AlertDialog(
        title: const Text('Profile Image'),
        content: const SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Text('Profile Image'),
              Text('Profile Image file is missing'),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Close'),
          ),
        ],
      );
    }
  }

  Future<void> loadProfileImage() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final imagePath = '${appDocDir.path}/profile.png';

    final file = File(imagePath);

    if (await file.exists()) {
      setState(() {
        _image = file;
        print('File path: $imagePath');
      });
    } else {
      print('File not found in $imagePath');
    }
  }

  Future<void> _loadPreference() async {
    //Create an instance of shared preference
    final prefs = await SharedPreferences.getInstance();
    nameTextEditingCtrl.text =
        prefs.getString('name') ?? ''; // default value is empty
    emailTextEditingCtrl.text = prefs.getString('email') ?? '';
  }

  Future<void> _savePreference() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('name', nameTextEditingCtrl.text);
    prefs.setString('email', emailTextEditingCtrl.text);
  }

  @override
  void initState() {
    super.initState();
    _loadPreference();
    loadProfileImage();
  }

  @override
  void dispose() {
    super.dispose();
    nameTextEditingCtrl.dispose();
    emailTextEditingCtrl.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your name';
    }
    final nameRegex = RegExp(r"^[a-zA-Z\s'-]+$");
    if (!nameRegex.hasMatch(value)) {
      return 'Name can only contain letters, spaces, hyphens and apostrophes';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    final emailRegex = RegExp(r"^[\w\.-]+@[a-zA-Z\d\.-]+\.[a-zA-Z]{2,}$");
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            spacing: 8.0,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _image == null
                  ? Image.asset('assets/profile.png', width: 150, height: 150)
                  : Image.file(_image!, width: 150, height: 150),
              const SizedBox(height: 8.0),
              IconButton(
                onPressed: () {
                  getImageFromGallery();
                },
                icon: const Icon(Icons.edit),
                color: Colors.grey,
              ),
              const SizedBox(height: 8.0),
              ElevatedButton(
                onPressed: () {
                  savePicture();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile  image saved')),
                  );
                },
                child: const Text('Save'),
              ),

              TextFormField(
                controller: nameTextEditingCtrl,
                keyboardType: TextInputType.name,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Name',
                ),
                validator: _validateName,
              ),

              TextFormField(
                controller: emailTextEditingCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Email',
                ),
                validator: _validateEmail,
              ),

              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _savePreference();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Saved successfully!')),
                    );
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
