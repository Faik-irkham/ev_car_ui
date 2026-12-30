import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';
import 'app_page.dart';
import 'status_card.dart';

class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ),
        const SizedBox(height: AppSpacing.md),
        StatusCard(title: 'Segera hadir', message: description),
      ],
    );
  }
}
