import 'package:hive_flutter/hive_flutter.dart';
import 'package:posts_offline/core/features/posts/data/models/post_model.dart';

import 'hive_boxes.dart';

class HiveService {
  HiveService._();

  static Future<void> init() async {
    await Hive.initFlutter();

    await Future.wait([
      Hive.openBox(HiveBoxes.theme),
      Hive.openBox<PostModel>(HiveBoxes.posts),
    ]);
  }

  static Box get themeBox => Hive.box(HiveBoxes.theme);

  static Box get postsBox => Hive.box(HiveBoxes.posts);

}
