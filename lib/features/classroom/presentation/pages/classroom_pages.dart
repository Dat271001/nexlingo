import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../domain/entities/classroom.dart';
import '../../domain/use_cases/classroom_use_cases.dart';
import '../bloc/classroom_cubit.dart';
import '../widgets/classroom_widgets.dart';

abstract final class ClassroomLocations {
  static const classes = '/classrooms';
  static String course(int id, {int? materialId}) => Uri(
    path: '$classes/$id',
    queryParameters: materialId == null ? null : {'materialId': '$materialId'},
  ).toString();
}

final class ClassroomsPage extends StatefulWidget {
  const ClassroomsPage({required this.useCases, super.key});
  final ClassroomUseCases useCases;
  @override
  State<ClassroomsPage> createState() => _ClassroomsPageState();
}

final class _ClassroomsPageState extends State<ClassroomsPage> {
  late final cubit = ClassroomListCubit<StudentCourse>(
    (page) => widget.useCases.getCourses(page: page),
  )..load();
  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClassroomInteractionTheme(
    child: Scaffold(
      appBar: nexLingoAppBar(context, title: Text(context.l10n.classroomTitle)),
      body: ClassroomListView(
        cubit: cubit,
        empty: ClassroomEmpty(
          title: context.l10n.classroomEmpty,
          description: context.l10n.classroomEmptyBody,
        ),
        itemBuilder: (context, course, _) => CourseTile(
          key: ValueKey(course.id),
          course: course,
          onTap: () async {
            await context.push<void>(ClassroomLocations.course(course.id));
            if (mounted) await cubit.load();
          },
        ),
      ),
    ),
  );
}

final class ClassroomDetailPage extends StatefulWidget {
  const ClassroomDetailPage({
    required this.useCases,
    required this.courseId,
    required this.assignmentsBuilder,
    required this.onTopic,
    required this.onUpgrade,
    this.materialId,
    super.key,
  });
  final ClassroomUseCases useCases;
  final int courseId;
  final int? materialId;
  final Widget Function(BuildContext, int) assignmentsBuilder;
  final void Function(BuildContext, int) onTopic;
  final VoidCallback onUpgrade;
  @override
  State<ClassroomDetailPage> createState() => _ClassroomDetailPageState();
}

final class _ClassroomDetailPageState extends State<ClassroomDetailPage>
    with SingleTickerProviderStateMixin {
  late final detail = ClassroomDetailCubit(widget.useCases, widget.courseId)
    ..load();
  late final syllabus = ClassroomListCubit<SyllabusLesson>(
    (page) => widget.useCases.getSyllabus(widget.courseId, page: page),
  );
  late final materials = ClassroomListCubit<ClassMaterial>((_) async {
    final result = await widget.useCases.getMaterials(widget.courseId);
    return result.fold(
      onSuccess: (items) => Result.success(
        ClassroomPage(
          items: items,
          page: 0,
          totalPages: items.isEmpty ? 0 : 1,
          totalElements: items.length,
        ),
      ),
      onFailure: Result.failure,
    );
  });
  late final opener = MaterialOpenCubit(widget.useCases);
  late final tabs = TabController(
    length: 3,
    vsync: this,
    initialIndex: widget.materialId == null ? 0 : 2,
  )..addListener(_tabChanged);
  int selected = 0;
  int? selectedMaterial;
  bool accessLost = false;
  AppFailure? accessFailure;

  @override
  void initState() {
    super.initState();
    selected = widget.materialId == null ? 0 : 2;
    selectedMaterial = widget.materialId;
  }

  void _tabChanged() {
    if (selected == tabs.index) return;
    setState(() => selected = tabs.index);
    _loadTab();
  }

  void _loadTab() {
    if (selected == 1 &&
        (!syllabus.state.loaded || syllabus.state.failure != null)) {
      unawaited(syllabus.load());
    }
    if (selected == 2 &&
        (!materials.state.loaded || materials.state.failure != null)) {
      unawaited(materials.load());
    }
  }

  void _material(int id) {
    setState(() => selectedMaterial = id);
    tabs.animateTo(2);
    if (selected == 2 && !materials.state.loaded) unawaited(materials.load());
  }

  void _checkAccess(AppFailure? failure) {
    if (failure?.cause case ClassroomFailure(accessLost: true)) {
      setState(() {
        accessLost = true;
        accessFailure = failure;
      });
    }
  }

  @override
  void dispose() {
    tabs.dispose();
    unawaited(detail.close());
    unawaited(syllabus.close());
    unawaited(materials.close());
    unawaited(opener.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ClassroomInteractionTheme(
      child: Scaffold(
        appBar: nexLingoAppBar(context, title: Text(l.classroomDetailTitle)),
        body: _ClassroomBackdrop(
          child: MultiBlocListener(
            listeners: [
              BlocListener<
                ClassroomListCubit<SyllabusLesson>,
                ClassroomListState<SyllabusLesson>
              >(
                bloc: syllabus,
                listener: (_, state) => _checkAccess(state.failure),
              ),
              BlocListener<
                ClassroomListCubit<ClassMaterial>,
                ClassroomListState<ClassMaterial>
              >(
                bloc: materials,
                listener: (_, state) => _checkAccess(state.failure),
              ),
              BlocListener<MaterialOpenCubit, MaterialOpenState>(
                bloc: opener,
                listener: (_, state) => _checkAccess(state.failure),
              ),
            ],
            child: BlocConsumer<ClassroomDetailCubit, ClassroomDetailState>(
              bloc: detail,
              listener: (_, state) {
                if (state.course != null) _loadTab();
              },
              builder: (context, state) => AppErrorFeedback(
                message: (state.failure ?? accessFailure) == null
                    ? null
                    : classroomError(
                        context,
                        (state.failure ?? accessFailure)!,
                      ),
                errorIdentity: state.failure ?? accessFailure,
                child: state.course == null || accessLost
                    ? ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          if (state.loading)
                            const NexLingoSkeleton(rows: 4)
                          else ...[
                            if (accessLost ||
                                state.failure?.cause is ClassroomFailure)
                              ClassroomEmpty(title: l.classroomNotAvailable),
                            TextButton.icon(
                              icon: const Icon(Icons.refresh),
                              label: Text(l.vocabRetry),
                              onPressed: () {
                                setState(() {
                                  accessLost = false;
                                  accessFailure = null;
                                });
                                unawaited(detail.load());
                              },
                            ),
                            if ((state.failure ?? accessFailure)?.cause
                                case ClassroomFailure(code: 9013))
                              TextButton(
                                onPressed: widget.onUpgrade,
                                child: Text(l.billingBuy),
                              ),
                          ],
                        ],
                      )
                    : NestedScrollView(
                        headerSliverBuilder: (context, _) => [
                          SliverToBoxAdapter(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: ContentConstraints.readableMaxWidth,
                                ),
                                child: _CourseHeader(course: state.course!),
                              ),
                            ),
                          ),
                        ],
                        body: Column(
                          children: [
                            _ClassroomTabs(controller: tabs),
                            Expanded(
                              child: switch (selected) {
                                1 => ClassroomListView(
                                  cubit: syllabus,
                                  empty: ClassroomEmpty(
                                    title: l.classroomNoSyllabus,
                                  ),
                                  itemBuilder: (context, lesson, index) =>
                                      _LessonTile(
                                        lesson: lesson,
                                        showWeek:
                                            index == 0 ||
                                            syllabus
                                                    .state
                                                    .items[index - 1]
                                                    .week !=
                                                lesson.week,
                                        onMaterial: _material,
                                        onTopic: (id) =>
                                            widget.onTopic(context, id),
                                      ),
                                ),
                                2 => _materials(context),
                                _ => widget.assignmentsBuilder(
                                  context,
                                  widget.courseId,
                                ),
                              },
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _materials(
    BuildContext context,
  ) => BlocBuilder<MaterialOpenCubit, MaterialOpenState>(
    bloc: opener,
    builder: (context, opening) => AppErrorFeedback(
      message: opening.failure == null
          ? null
          : classroomError(context, opening.failure!),
      errorIdentity: opening.failure,
      child: ClassroomListView(
        cubit: materials,
        empty: AppErrorFeedback(
          message: selectedMaterial == null
              ? null
              : context.l10n.classroomMaterialMissing,
          errorIdentity: selectedMaterial,
          child: ClassroomEmpty(title: context.l10n.classroomNoMaterials),
        ),
        itemBuilder: (context, material, index) {
          // A notification target is presented first without hiding other files.
          final items = [...materials.state.items];
          final targetIndex = items.indexWhere(
            (item) => item.id == selectedMaterial,
          );
          if (targetIndex > 0) {
            items.insert(0, items.removeAt(targetIndex));
          }
          final item = items[index];
          return Column(
            children: [
              if (index == 0 &&
                  selectedMaterial != null &&
                  !items.any((item) => item.id == selectedMaterial))
                AppErrorFeedback(
                  message: context.l10n.classroomMaterialMissing,
                  errorIdentity: selectedMaterial,
                ),
              _MaterialTile(
                item: item,
                selected: item.id == selectedMaterial,
                opening: opening.id == item.id,
                onOpen: opening.id == null ? () => opener.open(item) : null,
              ),
            ],
          );
        },
      ),
    ),
  );
}

final class _ClassroomBackdrop extends StatelessWidget {
  const _ClassroomBackdrop({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: colors.surface),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Opacity(
              opacity: dark ? .05 : .45,
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.white],
                  stops: [0, .3],
                ).createShader(bounds),
                child: Image.asset(
                  'assets/images/progress_card_background.png',
                  height: 240,
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomRight,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

final class _CourseHeader extends StatelessWidget {
  const _CourseHeader({required this.course});
  final StudentCourse course;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        height: 72,
        child: ColoredBox(color: Theme.of(context).colorScheme.surface),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Container(
          key: const Key('classroomOverview'),
          padding: const EdgeInsets.all(AppSpacing.space4),
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              Theme.of(context).colorScheme.primary.withValues(alpha: .04),
              Theme.of(context).colorScheme.surface,
            ),
            image: DecorationImage(
              image: const AssetImage(
                'assets/images/progress_card_background.png',
              ),
              fit: BoxFit.cover,
              opacity: Theme.of(context).brightness == Brightness.dark
                  ? .07
                  : .85,
            ),
            borderRadius: BorderRadius.circular(AppRadius.x2Large),
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: .16),
            ),
            boxShadow: [
              BoxShadow(
                color: Theme.of(
                  context,
                ).colorScheme.shadow.withValues(alpha: .10),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      course.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Icon(
                    Icons.school_outlined,
                    size: 24,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
              if (course.teacherName != null) ...[
                const SizedBox(height: 8),
                ClassroomMetadata(
                  icon: Icons.person_outline_rounded,
                  text:
                      '${context.l10n.classroomTeacher}: ${course.teacherName}',
                ),
              ],
              if (course.cefr != null || course.startDate != null)
                const SizedBox(height: AppSpacing.space3),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (course.cefr != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: CourseLevel(course.cefr!),
                    ),
                  if (course.startDate != null)
                    ClassroomMetadata(
                      icon: Icons.calendar_today_outlined,
                      text: [
                        classroomDate(context, course.startDate!),
                        if (course.endDate != null)
                          classroomDate(context, course.endDate!),
                      ].join(' - '),
                    ),
                ],
              ),
              if (course.description != null) ...[
                const SizedBox(height: 12),
                Text(
                  course.description!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

final class _ClassroomTabs extends StatelessWidget {
  const _ClassroomTabs({required this.controller});
  final TabController controller;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ContentConstraints.readableMaxWidth,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scrollable =
                  constraints.maxWidth < 280 ||
                  MediaQuery.textScalerOf(context).scale(14) > 18;
              return Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: .5,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.shadow.withValues(alpha: .07),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space1,
                ),
                child: TabBar(
                  key: const Key('classroomTabs'),
                  controller: controller,
                  isScrollable: scrollable,
                  tabAlignment: scrollable
                      ? TabAlignment.start
                      : TabAlignment.fill,
                  dividerHeight: 0,
                  labelPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space3,
                  ),
                  splashFactory: NoSplash.splashFactory,
                  overlayColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.focused)
                        ? theme.colorScheme.primary.withValues(alpha: .12)
                        : Colors.transparent,
                  ),
                  labelColor: theme.colorScheme.onPrimary,
                  unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                  labelStyle: theme.textTheme.labelLarge,
                  unselectedLabelStyle: theme.textTheme.labelLarge,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicatorPadding: const EdgeInsets.symmetric(vertical: 5),
                  indicator: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  tabs: [
                    Tab(height: 46, text: l.roundAssignments),
                    Tab(height: 46, text: l.classroomSyllabus),
                    Tab(height: 46, text: l.classroomMaterials),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

final class _MaterialTile extends StatelessWidget {
  const _MaterialTile({
    required this.item,
    required this.selected,
    required this.opening,
    required this.onOpen,
  });
  final ClassMaterial item;
  final bool selected, opening;
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space3),
      child: Material(
        color: theme.colorScheme.surface,
        elevation: 2,
        shadowColor: theme.colorScheme.shadow.withValues(alpha: .12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
          side: BorderSide(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
          ),
        ),
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color:
                        (item.fileType.toUpperCase() == 'PDF'
                                ? theme.colorScheme.error
                                : theme.colorScheme.primary)
                            .withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                  child: Icon(
                    switch (item.fileType.toUpperCase()) {
                      'MP3' => Icons.headphones_outlined,
                      'MP4' => Icons.play_circle_outline,
                      'PDF' => Icons.picture_as_pdf_outlined,
                      _ => Icons.description_outlined,
                    },
                    size: 26,
                    color: item.fileType.toUpperCase() == 'PDF'
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: theme.textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        [
                          item.fileType,
                          if (item.sizeKb != null) '${item.sizeKb} KB',
                          if (item.uploadedAt != null)
                            classroomDate(context, item.uploadedAt!),
                        ].join(' · '),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (opening)
                  const SizedBox.square(
                    dimension: 48,
                    child: Center(
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                else
                  IconButton(
                    tooltip: context.l10n.classroomOpen,
                    onPressed: onOpen,
                    icon: Icon(
                      Icons.open_in_new_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.lesson,
    required this.showWeek,
    required this.onMaterial,
    required this.onTopic,
  });
  final SyllabusLesson lesson;
  final bool showWeek;
  final ValueChanged<int> onMaterial, onTopic;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showWeek)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    '${context.l10n.classroomWeek} ${lesson.week}',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                const Expanded(child: Divider(height: 1)),
              ],
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Icon(
                Icons.event_outlined,
                size: 24,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (lesson.scheduledDate != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: ClassroomMetadata(
                        icon: Icons.event_outlined,
                        text: classroomDate(context, lesson.scheduledDate!),
                      ),
                    ),
                  if (lesson.description != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        lesson.description!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (lesson.materialId != null || lesson.topics.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: AppSpacing.space3),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space3),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: .05),
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (lesson.materialId != null)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      alignment: AlignmentDirectional.centerStart,
                    ),
                    onPressed: () => onMaterial(lesson.materialId!),
                    icon: const Icon(Icons.attach_file, size: 18),
                    label: Text(context.l10n.classroomAttachment),
                  ),
                for (final topic in lesson.topics)
                  InkWell(
                    onTap: () => onTopic(topic.id),
                    borderRadius: BorderRadius.circular(AppRadius.small),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.space2,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.style_outlined,
                              size: 20,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.space2),
                            Expanded(
                              child: Text(
                                Localizations.localeOf(context).languageCode ==
                                        'vi'
                                    ? topic.nameVi
                                    : topic.nameEn,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            const Icon(Icons.chevron_right, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.space3),
      ],
    ),
  );
}
