import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';

/// Renders a [Future] with consistent loading and error states across screens.
class FutureView<T> extends StatelessWidget {
  const FutureView({super.key, required this.future, required this.builder});

  final Future<T> future;
  final Widget Function(BuildContext context, T data) builder;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded, size: 40, color: Theme.of(context).colorScheme.error),
                const SizedBox(height: 12),
                const Text(AppStrings.loadError),
              ],
            ),
          );
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        return builder(context, snapshot.requireData);
      },
    );
  }
}
