import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations - iPhone only, portrait
  // Use the MethodChannel approach for older Flutter versions
  // system.setPreferredOrientations(...) is not directly available;
  // this is handled via AndroidManifest.xml and Info.plist instead.

  runApp(const SubmitraApp());
}