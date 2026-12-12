import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import '../../../safety/domain/entities/report_reason.dart';
import '../../../safety/presentation/widgets/block_profile_dialog.dart';
import '../../../safety/presentation/widgets/report_profile_sheet.dart';
import '../../domain/entities/discovery_profile.dart';
import '../widgets/discovery_action_bar.dart';
import '../widgets/discovery_badges.dart';

/// Full profile detail view opened from the Discovery card with shared-portrait
/// Hero continuity, interactive photo gallery, pinned scroll header, and
/// modular cards.
class DiscoveryProfileDetailPage extends StatefulWidget {
  const DiscoveryProfileDetailPage({
    required this.profile,
    required this.onPass,
    required this.onConnect,
    this.onBlock,
    this.onReport,
    this.initialPhotoIndex = 0,
    this.isPreview = false,
    super.key,
  });

  final DiscoveryProfile profile;
  final int initialPhotoIndex;
  final bool isPreview;
  final VoidCallback onPass;
  final VoidCallback onConnect;
  final Future<void> Function()? onBlock;
  final Future<void> Function(ReportSubmission submission)? onReport;

  @override
  State<DiscoveryProfileDetailPage> createState() =>
      _DiscoveryProfileDetailPageState();
}

class _DiscoveryProfileDetailPageState
    extends State<DiscoveryProfileDetailPage> {
  static const double _collapseThreshold = 300;

  late final ScrollController _scrollController;
  late int _photoIndex;
  bool _isCollapsed = false;

  @override
  void initState() {
    super.initState();
    final maxIndex = widget.profile.photos.length - 1;
    _photoIndex = widget.initialPhotoIndex.clamp(0, maxIndex);
    _scrollController = ScrollController()..addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  void _handleScroll() {
    final collapsed =
        _scrollController.hasClients &&
        _scrollController.offset >= _collapseThreshold;
    if (collapsed != _isCollapsed) {
      setState(() => _isCollapsed = collapsed);
    }
  }

  void _previousPhoto() {
    final count = widget.profile.photos.length;
    if (count <= 1) return;
    setState(() {
      _photoIndex = _photoIndex == 0 ? count - 1 : _photoIndex - 1;
    });
  }

  void _nextPhoto() {
    final count = widget.profile.photos.length;
    if (count <= 1) return;
    setState(() {
      _photoIndex = (_photoIndex + 1) % count;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = widget.profile;
    final fastDuration = AppMotion.resolve(context, AppMotion.fast);
    final safeIndex = _photoIndex.clamp(0, profile.photos.length - 1);
    final activePhoto = profile.photos[safeIndex];

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverAppBar(
                expandedHeight: 440,
                stretch: true,
                pinned: true,
                automaticallyImplyLeading: false,
                backgroundColor: AppColors.warmPaper,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                titleSpacing: AppSpacing.md,
                title: IgnorePointer(
                  ignoring: !_isCollapsed,
                  child: AnimatedOpacity(
                    opacity: _isCollapsed ? 1 : 0,
                    duration: fastDuration,
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${profile.name} ${profile.age}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (profile.isVerified) ...[
                          const SizedBox(width: 6),
                          const VerifiedAccountBadge(),
                        ],
                      ],
                    ),
                  ),
                ),
                actions: [
                  if (_isCollapsed)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: EditorialPressable(
                        semanticLabel: 'Volver',
                        haptic: EditorialHaptic.selection,
                        borderRadius: BorderRadius.circular(999),
                        minSize: const Size(44, 44),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.ink.withValues(alpha: 0.1),
                            ),
                          ),
                          child: const Icon(
                            Icons.keyboard_arrow_down,
                            size: 24,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'discovery-portrait-${profile.id}',
                        child: AnimatedSwitcher(
                          duration: fastDuration,
                          switchInCurve: AppMotion.standardCurve,
                          switchOutCurve: AppMotion.standardCurve,
                          layoutBuilder: (currentChild, previousChildren) {
                            return Stack(
                              fit: StackFit.expand,
                              children: [...previousChildren, ?currentChild],
                            );
                          },
                          child: EditorialPortraitBackdrop(
                            key: ValueKey<String>(
                              'detail-photo-${profile.id}-$safeIndex',
                            ),
                            photo: activePhoto,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.translucent,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                _previousPhoto();
                              },
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.translucent,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                _nextPhoto();
                              },
                            ),
                          ),
                        ],
                      ),
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.42, 1.0],
                              colors: [
                                Colors.transparent,
                                AppColors.ink.withValues(alpha: 0.78),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (profile.photos.length > 1)
                                Row(
                                  children: List.generate(
                                    profile.photos.length,
                                    (index) {
                                      final isCurrent = index == safeIndex;
                                      return Expanded(
                                        child: AnimatedContainer(
                                          duration: fastDuration,
                                          curve: AppMotion.standardCurve,
                                          height: isCurrent ? 3.5 : 3.0,
                                          margin: EdgeInsets.only(
                                            right:
                                                index ==
                                                    profile.photos.length - 1
                                                ? 0
                                                : 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isCurrent
                                                ? AppColors.white
                                                : AppColors.white.withValues(
                                                    alpha: 0.34,
                                                  ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              const SizedBox(height: AppSpacing.sm),
                              IgnorePointer(
                                ignoring: _isCollapsed,
                                child: AnimatedOpacity(
                                  opacity: _isCollapsed ? 0 : 1,
                                  duration: fastDuration,
                                  child: EditorialGlassIconButton(
                                    icon: Icons.keyboard_arrow_down,
                                    semanticLabel: 'Volver',
                                    iconSize: 26,
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: AppSpacing.lg,
                        right: AppSpacing.lg,
                        bottom: 48,
                        child: IgnorePointer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      '${profile.name} ${profile.age}',
                                      style: theme.textTheme.displaySmall
                                          ?.copyWith(color: AppColors.white),
                                    ),
                                  ),
                                  if (profile.isVerified) ...[
                                    const SizedBox(width: 8),
                                    const VerifiedAccountBadge(
                                      onDarkBackground: true,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                profile.locationLabel,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.white.withValues(
                                    alpha: 0.92,
                                  ),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: -1,
                        child: Container(
                          height: 28,
                          decoration: const BoxDecoration(
                            color: AppColors.warmPaper,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  color: AppColors.warmPaper,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    124,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (profile.isFounderGold || profile.isVerified) ...[
                        Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (profile.isFounderGold) const FounderGoldBadge(),
                            if (profile.isVerified)
                              const VerifiedAccountBadge(showLabel: true),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (profile.intentions.isNotEmpty) ...[
                        _ProfileSectionCard(
                          icon: Icons.search_rounded,
                          title: 'En busca de',
                          child: Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: profile.intentions.asMap().entries.map((
                              entry,
                            ) {
                              final isPrimary = entry.key == 0;
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isPrimary
                                      ? AppColors.deepViolet
                                      : AppColors.lavender.withValues(
                                          alpha: 0.25,
                                        ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  entry.value.label,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontSize: 13,
                                    color: isPrimary
                                        ? AppColors.white
                                        : AppColors.ink,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (profile.fullBio.trim().isNotEmpty) ...[
                        _ProfileSectionCard(
                          icon: Icons.format_quote_rounded,
                          title: 'Sobre mí',
                          child: Text(
                            profile.fullBio,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: AppColors.ink,
                              height: 1.52,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      _ProfileSectionCard(
                        icon: Icons.person_outline_rounded,
                        title: 'Lo básico',
                        child: _DividedList(
                          items: [
                            _InfoRowItem(
                              icon: Icons.location_on_outlined,
                              text: profile.distanceBand.fullLabel,
                            ),
                            if (profile.city.trim().isNotEmpty)
                              _InfoRowItem(
                                icon: Icons.home_outlined,
                                text: 'Vive en ${profile.city}',
                              ),
                            if (profile.occupation != null)
                              _InfoRowItem(
                                icon: Icons.work_outline_rounded,
                                text: profile.occupation!,
                              ),
                            if (profile.education != null)
                              _InfoRowItem(
                                icon: Icons.school_outlined,
                                text: profile.education!,
                              ),
                            if (profile.heightCm != null)
                              _InfoRowItem(
                                icon: Icons.straighten_rounded,
                                text: '${profile.heightCm} cm',
                              ),
                          ],
                        ),
                      ),
                      if (profile.lifestyle.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        _ProfileSectionCard(
                          icon: Icons.auto_awesome_outlined,
                          title: 'Estilo de vida',
                          child: _DividedList(
                            items: profile.lifestyle
                                .map(
                                  (item) => _LabeledRowItem(
                                    label: item.label,
                                    value: item.value,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                      if (profile.promptQuestion != null &&
                          profile.promptAnswer != null &&
                          profile.promptAnswer!.trim().isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        _ProfileSectionCard(
                          icon: Icons.chat_bubble_outline_rounded,
                          title: profile.promptQuestion!,
                          child: Text(
                            profile.promptAnswer!,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.ink,
                              height: 1.32,
                            ),
                          ),
                        ),
                      ],
                      if (profile.interests.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        _ProfileSectionCard(
                          icon: Icons.interests_outlined,
                          title: 'Intereses',
                          child: Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: profile.interests
                                .map(
                                  (interest) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 13,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.warmPaper,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: AppColors.ink.withValues(
                                          alpha: 0.08,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      interest,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: AppColors.ink,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                      if (!widget.isPreview) ...[
                        const SizedBox(height: AppSpacing.lg),
                        _SafetyActionButton(
                          label: 'Bloquear a ${profile.name}',
                          color: AppColors.ink,
                          onPressed: () => _handleBlock(context),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _SafetyActionButton(
                          label: 'Reportar a ${profile.name}',
                          color: AppColors.passCoral,
                          onPressed: () => _handleReport(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (!widget.isPreview)
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: SafeArea(
                top: false,
                child: DiscoveryActionBar(
                  variant: DiscoveryActionBarVariant.floatingSheet,
                  onPass: () {
                    Navigator.of(context).pop();
                    widget.onPass();
                  },
                  onConnect: () {
                    Navigator.of(context).pop();
                    widget.onConnect();
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _handleBlock(BuildContext context) async {
    final confirmed = await showBlockProfileDialog(
      context,
      profileName: widget.profile.name,
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await widget.onBlock?.call();
    } catch (_) {
      if (!context.mounted) return;
      messenger
        ?..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'No pudimos bloquear a ${widget.profile.name}. Intentá de nuevo.',
            ),
          ),
        );
      return;
    }
    if (!context.mounted) return;

    Navigator.of(context).pop();
    widget.onPass();
    messenger
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${widget.profile.name} fue bloqueado/a. No volverán a verse.',
          ),
        ),
      );
  }

  Future<void> _handleReport(BuildContext context) async {
    final submission = await showReportProfileSheet(
      context,
      profileName: widget.profile.name,
    );
    if (submission == null || !context.mounted) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await widget.onReport?.call(submission);
    } catch (_) {
      if (!context.mounted) return;
      messenger
        ?..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'No pudimos enviar el reporte sobre ${widget.profile.name}. Intentá de nuevo.',
            ),
          ),
        );
      return;
    }
    if (!context.mounted) return;

    Navigator.of(context).pop();
    widget.onPass();
    messenger
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            submission.alsoBlock
                ? 'Reportamos y bloqueamos a ${widget.profile.name}.'
                : 'Gracias por avisarnos. Revisaremos el reporte sobre ${widget.profile.name}.',
          ),
        ),
      );
  }
}

class _ProfileSectionCard extends StatelessWidget {
  const _ProfileSectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 17,
                color: AppColors.deepViolet.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _DividedList extends StatelessWidget {
  const _DividedList({required this.items});

  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0)
            Divider(
              height: 20,
              thickness: 1,
              color: AppColors.ink.withValues(alpha: 0.07),
            ),
          items[i],
        ],
      ],
    );
  }
}

class _InfoRowItem extends StatelessWidget {
  const _InfoRowItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.ink.withValues(alpha: 0.65)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _LabeledRowItem extends StatelessWidget {
  const _LabeledRowItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.ink.withValues(alpha: 0.62),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SafetyActionButton extends StatelessWidget {
  const _SafetyActionButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return EditorialPressable(
      haptic: EditorialHaptic.selection,
      borderRadius: BorderRadius.circular(18),
      minSize: const Size(double.infinity, 52),
      onPressed: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
