import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../content.dart';
import '../design/reveal.dart';
import '../design/site_scaffold.dart';
import '../design/tokens.dart';

/// "All your tools, data, and people unified in one dashboard", over a
/// full-width panel with rounded top corners that plays
/// [SiteMedia.dashboardVideo] — or, until one is set, shows a placeholder.
class DashboardSection extends StatelessWidget {
  const DashboardSection({
    super.key,
    required this.compact,
    this.video = SiteMedia.dashboardVideo,
  });

  final bool compact;

  /// A URL or bundled asset path; null shows the placeholder.
  final String? video;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = math.min(
        width / GtsLayout.panelAspect,
        GtsLayout.panelMaxHeight,
      );
      final radius = compact ? 24.0 : GtsLayout.panelRadius;
      return Column(
        children: [
          SiteColumn(
            compact: compact,
            child: Reveal(
              child: SectionTitle(
                SiteCopy.dashboardTitle,
                compact: compact,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          SizedBox(height: compact ? 32 : 70),
          Reveal(
            child: SizedBox(
              width: width,
              height: compact ? math.max(height, 260) : height,
              child: DashboardPanel(video: video, radius: radius),
            ),
          ),
        ],
      );
    },
  );
}

/// The panel itself: a thin dark outline, top corners rounded, open at the
/// bottom as the frame draws it.
class DashboardPanel extends StatelessWidget {
  const DashboardPanel({super.key, required this.video, required this.radius});

  final String? video;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.vertical(top: Radius.circular(radius));
    return Container(
      decoration: BoxDecoration(
        color: GtsColors.paper,
        borderRadius: shape,
        border: Border.all(color: GtsColors.panelStroke, width: 1),
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: video == null
            ? const _Placeholder()
            : _DashboardVideo(source: video!),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final compact = GtsLayout.isCompact(MediaQuery.sizeOf(context));
    return Semantics(
      label: SiteCopy.dashboardVideoLabel,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.play_circle_outline_rounded,
              size: compact ? 40 : 56,
              color: GtsColors.grey300,
            ),
            const SizedBox(height: 8),
            Text(
              SiteCopy.dashboardPlaceholder,
              style: compact
                  ? GtsType.panelCaptionCompact
                  : GtsType.panelCaption,
            ),
          ],
        ),
      ),
    );
  }
}

/// Plays the walkthrough muted and looping, cover-fitted to the panel.
/// Falls back to the placeholder if it cannot load.
class _DashboardVideo extends StatefulWidget {
  const _DashboardVideo({required this.source});
  final String source;

  @override
  State<_DashboardVideo> createState() => _DashboardVideoState();
}

class _DashboardVideoState extends State<_DashboardVideo> {
  late final VideoPlayerController _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final s = widget.source;
    _controller = s.startsWith('http')
        ? VideoPlayerController.networkUrl(Uri.parse(s))
        : VideoPlayerController.asset(s);
    _controller
        .initialize()
        .then((_) async {
          await _controller.setVolume(0);
          await _controller.setLooping(true);
          await _controller.play();
          if (mounted) setState(() {});
        })
        .catchError((Object _) {
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed || !_controller.value.isInitialized) {
      return const _Placeholder();
    }
    final size = _controller.value.size;
    return Semantics(
      label: SiteCopy.dashboardVideoLabel,
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: VideoPlayer(_controller),
        ),
      ),
    );
  }
}
