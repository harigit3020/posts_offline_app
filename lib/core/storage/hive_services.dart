import 'package:hive_flutter/hive_flutter.dart';
import 'package:posts_offline/features/posts/data/models/post_model.dart';

import 'hive_boxes.dart';

class HiveService {
  HiveService._();

  static Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(PostModelAdapter().typeId)) {
      Hive.registerAdapter(PostModelAdapter());
    }

    await Future.wait([
      Hive.openBox(HiveBoxes.theme),
      Hive.openBox<PostModel>(HiveBoxes.posts),
      Hive.openBox(HiveBoxes.metadata),
    ]);
  }

  static Box get themeBox => Hive.box(HiveBoxes.theme);

  static Box<PostModel> get postsBox => Hive.box<PostModel>(HiveBoxes.posts);

  static Box get metadataBox => Hive.box(HiveBoxes.metadata);

}
