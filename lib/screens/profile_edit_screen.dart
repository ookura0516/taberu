import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/profile_provider.dart';
import '../widgets/restriction_selector.dart';

/// マイ制限（選択中の食事制限）の編集画面。
class ProfileEditScreen extends StatelessWidget {
  const ProfileEditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<ProfileProvider>().activeIds.length;
    return Scaffold(
      appBar: AppBar(title: Text('マイ制限（$count件）')),
      body: const RestrictionSelector(),
    );
  }
}
