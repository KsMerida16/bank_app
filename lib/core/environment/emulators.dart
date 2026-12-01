import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Se activa solo con: --dart-define=USE_EMULATOR=true (y solo en debug).
const bool useEmulator = bool.fromEnvironment('USE_EMULATOR');
const String _emulatorHost = String.fromEnvironment(
  'EMULATOR_HOST',
  defaultValue: '10.0.2.2',
);

Future<void> connectToEmulators() async {
  if (!useEmulator || !kDebugMode) {
    debugPrint('[EMULATORS] DESACTIVADOS: usando Firebase real');
    return;
  }
  await FirebaseAuth.instance.useAuthEmulator(_emulatorHost, 9099);
  FirebaseFirestore.instance.useFirestoreEmulator(_emulatorHost, 8085);
  FirebaseFunctions.instance.useFunctionsEmulator(_emulatorHost, 5001);
  debugPrint('[EMULATORS] ACTIVADOS en $_emulatorHost');
}
