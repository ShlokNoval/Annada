import '../services/auto_translate_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../models/circle_data.dart';
import '../services/firestore_service.dart';

class SelectCircleScreen extends StatelessWidget {
  final List<CircleData> availableCircles;
  final FirestoreService _firestoreService = FirestoreService();

  SelectCircleScreen({
    super.key,
    required this.availableCircles,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
              icon: const Icon(Icons.help_outline),
              tooltip: loc.appHelp,
              onPressed: () => showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                          title: Text(loc.appHelp),
                          content: Text(loc.newsHint),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text(MaterialLocalizations.of(ctx)
                                    .okButtonLabel))
                          ])))
        ],
        title: Text(loc.selectCrop),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<List<String>>(
        stream: _firestoreService.getUserCrops(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) {
            return const SizedBox();
          }

          final selectedNames = snapshot.data!;

          final filteredCircles = availableCircles
              .where((circle) => !selectedNames.contains(circle.name))
              .toList();

          if (filteredCircles.isEmpty) {
            return Center(
              child: Text(loc.noMoreCrops),
            );
          }

          return ListView.builder(
            itemCount: filteredCircles.length,
            itemBuilder: (context, index) {
              final circle = filteredCircles[index];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: circle.imageUrl.isEmpty
                        ? null
                        : AssetImage(circle.imageUrl),
                    child: circle.imageUrl.isEmpty
                        ? const Icon(Icons.grass)
                        : null,
                  ),
                  title: Text(loc.cropNames[circle.name] ?? circle.name),
                  onTap: () async {
                    await _firestoreService.addCrop(circle.name);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
