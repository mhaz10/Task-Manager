import 'package:flutter/material.dart';
import 'package:task_manager/features/home/views/widgets/project_section.dart';
import 'package:task_manager/features/home/views/widgets/quick_add_widget.dart';


import 'header_widget.dart';

class HomeViewBody extends StatelessWidget {
  const HomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Header(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                QuickAddCard(),
                const SizedBox(height: 16),
                ProjectsSection(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
