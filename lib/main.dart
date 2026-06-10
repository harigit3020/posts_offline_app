import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posts_offline/app.dart';
import 'package:posts_offline/core/background/workmanager_service.dart';
import 'package:posts_offline/core/storage/hive_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveService.init();
  await WorkmanagerService.initialize();

  runApp(const ProviderScope(child: MainApp()));
}
