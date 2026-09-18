import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/screenshot_project.dart';
import '../../../data/models/styling/background_config.dart';
import '../../../data/models/styling/font_config.dart';
import '../../projects/providers/projects_provider.dart';
import '../data/styling_presets.dart';

class StylingBottomSheet extends ConsumerWidget {
  final ScreenshotProject project;

  const StylingBottomSheet({super.key, required this.project});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: DefaultTabController(
        length: 2,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Backgrounds', icon: Icon(Icons.wallpaper)),
                Tab(text: 'Fonts', icon: Icon(Icons.font_download_outlined)),
              ],
            ),
            SizedBox(
              height: 350,
              child: TabBarView(
                children: [
                  _buildBackgroundsList(context, ref),
                  _buildFontsList(context, ref),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundsList(BuildContext context, WidgetRef ref) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemCount: StylingPresets.backgrounds.length,
      itemBuilder: (context, index) {
        final preset = StylingPresets.backgrounds[index];
        final config = preset['config'] as BackgroundConfig;
        final name = preset['name'] as String;

        final bool isSelected = (config is SolidBackground &&
                project.design.background is SolidBackground &&
                (project.design.background as SolidBackground).color == config.color) ||
            (config is LinearGradientBackground &&
                project.design.background is LinearGradientBackground &&
                (project.design.background as LinearGradientBackground).colors.first ==
                    config.colors.first) ||
            (config is RadialGradientBackground &&
                project.design.background is RadialGradientBackground &&
                (project.design.background as RadialGradientBackground).colors.first ==
                    config.colors.first);

        return InkWell(
          onTap: () {
            ref.read(projectsProvider.notifier).updateBackground(project.id, config);
          },
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey.withValues(alpha: 0.3),
                      width: isSelected ? 3 : 1,
                    ),
                    gradient: config is LinearGradientBackground
                        ? LinearGradient(
                            colors: config.colors.map((c) => Color(c)).toList(),
                            begin: config.begin,
                            end: config.end,
                          )
                        : config is RadialGradientBackground
                            ? RadialGradient(
                                colors: config.colors.map((c) => Color(c)).toList(),
                                center: config.center,
                                radius: config.radius,
                              )
                            : null,
                    color: config is SolidBackground ? Color(config.color) : null,
                  ),
                  child: isSelected
                      ? const Center(
                          child: Icon(Icons.check_circle, color: Colors.white),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                name,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFontsList(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: StylingPresets.fonts.length,
      itemBuilder: (context, index) {
        final preset = StylingPresets.fonts[index];
        final config = preset['config'] as FontConfig;
        final name = preset['name'] as String;

        final isSelected = project.design.font.family == config.family;

        return ListTile(
          title: Text(
            name,
            style: TextStyle(
              fontFamily: config.family,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
          onTap: () {
            ref.read(projectsProvider.notifier).updateFont(project.id, config);
          },
        );
      },
    );
  }
}
