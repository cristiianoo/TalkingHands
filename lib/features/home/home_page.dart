import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/components/grouped_section.dart';
import 'package:talking_hands/design_system/components/large_title_page.dart';

class HomePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const LargeTitlePage(
      title: 'Talking Hands',
      slivers: [
        SliverToBoxAdapter(
          child: GroupedSection(
            header: 'Em breve',
            children: [
              ListTile(
                leading: Icon(Icons.school_rounded),
                title: Text('Lições'),
                subtitle: Text('Fase 3'),
              ),
              ListTile(
                leading: Icon(Icons.today_rounded),
                title: Text('Palavra do dia'),
                subtitle: Text('Fase 4'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
