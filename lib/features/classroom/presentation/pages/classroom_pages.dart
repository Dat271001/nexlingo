import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/ai_tutor/presentation/navigation/tutor_presentation.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_words_page.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/entities/classroom.dart';
import '../../domain/use_cases/classroom_use_cases.dart';
import '../bloc/classroom_cubit.dart';
import '../widgets/classroom_widgets.dart';
import '../widgets/course_curriculum_week.dart';
import '../widgets/course_dashboard_widgets.dart';
import '../widgets/course_floating_chat.dart';
import '../widgets/course_leaderboard_row.dart';
import 'course_catalog_detail_page.dart';

enum ClassroomCollection { enrolled, catalog, requests }

final class CourseDashboardInvalidation {
  final sections = <ClassroomCollection>{};
}

final class CourseCatalogPreview {
  CourseCatalogPreview(this.item);
  final CourseCatalogItem item;
  final changes = CourseDashboardInvalidation();
}

abstract final class ClassroomLocations {
  static const classes = '/classrooms';
  static const explore = '/classrooms?tab=explore';
  static String catalogDetail(int id) => '$classes/catalog/$id';
  static String collection(ClassroomCollection collection) =>
      '$classes?view=${collection.name}';
  static ClassroomCollection? collectionFromUri(Uri uri) =>
      switch (uri.queryParameters['view']) {
        'enrolled' => ClassroomCollection.enrolled,
        'catalog' => ClassroomCollection.catalog,
        'requests' => ClassroomCollection.requests,
        _ => null,
      };
  static String course(int id, {int? materialId, String? view}) => Uri(
    path: '$classes/$id',
    queryParameters:
        {
          if (materialId != null) 'materialId': '$materialId',
          if (view != null && view.isNotEmpty) 'view': view,
        }.isEmpty
        ? null
        : {
            if (materialId != null) 'materialId': '$materialId',
            if (view != null && view.isNotEmpty) 'view': view,
          },
  ).toString();
}

final class ClassroomsPage extends StatefulWidget {
  const ClassroomsPage({
    required this.useCases,
    this.initialTab = 0,
    this.messagesAction,
    this.collection,
    this.invalidation,
    this.catalogPreview,
    super.key,
  });
  final ClassroomUseCases useCases;
  final int initialTab;
  final Widget? messagesAction;
  final ClassroomCollection? collection;
  final CourseDashboardInvalidation? invalidation;
  final CourseCatalogItem? catalogPreview;
  @override
  State<ClassroomsPage> createState() => _ClassroomsPageState();
}

final class _ClassroomsPageState extends State<ClassroomsPage> {
  late final cubit = ClassroomListCubit<StudentCourse>(
    (page) => widget.useCases.getCourses(page: page),
  );
  late final requestsCubit = ClassroomListCubit<EnrollmentRequestItem>(
    (page) => widget.useCases.getEnrollmentRequests(page: page),
  );
  late final catalogCubit = ClassroomListCubit<CourseCatalogItem>(
    (page) => widget.useCases.getCatalog(page: page),
  );
  final _busyCourseIds = <int>{};
  final _confirmingCourseIds = <int>{};
  final _busyRequestIds = <int>{};
  bool _chatOnRight = true;

  EdgeInsets get _actionPadding =>
      _collection == null && widget.messagesAction != null
      ? (_chatOnRight
            ? const EdgeInsets.only(right: 64)
            : const EdgeInsets.only(left: 64))
      : EdgeInsets.zero;

  ClassroomCollection? get _collection =>
      widget.collection ??
      switch (widget.initialTab) {
        1 => ClassroomCollection.catalog,
        2 => ClassroomCollection.requests,
        _ => null,
      };

  @override
  void initState() {
    super.initState();
    if (widget.catalogPreview != null) return;
    switch (_collection) {
      case ClassroomCollection.enrolled:
        unawaited(cubit.load());
      case ClassroomCollection.catalog:
        unawaited(catalogCubit.load());
      case ClassroomCollection.requests:
        unawaited(requestsCubit.load());
      case null:
        unawaited(_refresh());
    }
  }

  Future<void> _refresh() =>
      Future.wait([cubit.load(), requestsCubit.load(), catalogCubit.load()]);

  Future<void> _openCollection(ClassroomCollection collection) async {
    final changes = CourseDashboardInvalidation();
    await context.push<void>(
      ClassroomLocations.collection(collection),
      extra: changes,
    );
    if (!mounted) return;
    await Future.wait([
      if (changes.sections.contains(ClassroomCollection.enrolled))
        cubit.refreshAfterCurrent(),
      if (changes.sections.contains(ClassroomCollection.requests))
        requestsCubit.refreshAfterCurrent(),
      if (changes.sections.contains(ClassroomCollection.catalog))
        catalogCubit.refreshAfterCurrent(),
    ]);
  }

  void _invalidate({bool enrolled = false}) {
    widget.invalidation?.sections.addAll({
      ClassroomCollection.catalog,
      ClassroomCollection.requests,
      if (enrolled) ClassroomCollection.enrolled,
    });
  }

  Future<void> _openCourse(StudentCourse course) async {
    await context.push<void>(ClassroomLocations.course(course.id));
    if (mounted) await cubit.load();
  }

  bool _openingPreview = false;
  bool _previewActionBusy = false;
  EnrollmentRequestItem? _previewRequest;

  Future<void> _runPreviewAction(Future<void> Function() action) async {
    if (_previewActionBusy) return;
    setState(() => _previewActionBusy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _previewActionBusy = false);
    }
  }

  Future<void> _openCatalogDetail(CourseCatalogItem item) async {
    if (_openingPreview) return;
    _openingPreview = true;
    final preview = CourseCatalogPreview(item);
    try {
      await context.push<void>(
        ClassroomLocations.catalogDetail(item.course.id),
        extra: preview,
      );
      if (!mounted || preview.changes.sections.isEmpty) return;
      widget.invalidation?.sections.addAll(preview.changes.sections);
      await Future.wait([
        if (preview.changes.sections.contains(ClassroomCollection.catalog))
          catalogCubit.refreshAfterCurrent(),
        if (preview.changes.sections.contains(ClassroomCollection.requests))
          requestsCubit.refreshAfterCurrent(),
        if (preview.changes.sections.contains(ClassroomCollection.enrolled))
          cubit.refreshAfterCurrent(),
      ]);
    } finally {
      _openingPreview = false;
    }
  }

  Future<void> _promptEnroll(AvailableCourse course) async {
    if (_busyCourseIds.contains(course.id) ||
        !_confirmingCourseIds.add(course.id)) {
      return;
    }
    final message = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EnrollRequestSheet(course: course),
    );
    if (!mounted) return;
    _confirmingCourseIds.remove(course.id);
    if (message == null) return;
    setState(() => _busyCourseIds.add(course.id));
    final result = await widget.useCases.requestEnrollment(
      course.id,
      message: message,
    );
    if (!mounted) return;
    if (result.isFailure) {
      setState(() => _busyCourseIds.remove(course.id));
      AppNotification.showError(
        message: classroomError(context, result.failureOrNull!),
      );
      return;
    }
    final request = result.dataOrNull!;
    if (widget.catalogPreview != null) {
      setState(() => _previewRequest = request);
    }
    requestsCubit.upsert(request, (item) => item.id == request.id);
    _invalidate(enrolled: request.status == 'APPROVED');
    AppNotification.showSuccess(
      message: switch (request.status) {
        'WAITLISTED' => context.l10n.classroomRequestWaitlisted,
        'APPROVED' => context.l10n.classroomRequestApproved,
        'REJECTED' => context.l10n.classroomRequestRejected,
        _ => context.l10n.classroomRequestSuccess,
      },
    );
    if (widget.catalogPreview == null) {
      await Future.wait([
        catalogCubit.refreshAfterCurrent(),
        requestsCubit.refreshAfterCurrent(),
        if (request.status == 'APPROVED' && _collection == null)
          cubit.refreshAfterCurrent(),
      ]);
    }
    if (mounted) setState(() => _busyCourseIds.remove(course.id));
  }

  Future<bool> _cancelRequest(EnrollmentRequestItem request) async {
    if (!_busyRequestIds.add(request.id)) return false;
    setState(() => _busyCourseIds.add(request.courseId));
    final result = await widget.useCases.cancelEnrollmentRequest(request.id);
    if (!mounted) return false;
    if (result.isSuccess) {
      _invalidate();
      if (widget.catalogPreview != null) {
        setState(() => _previewRequest = null);
      }
      AppNotification.showSuccess(
        message: context.l10n.classroomRequestCancelSuccess,
      );
      await Future.wait([
        catalogCubit.refreshAfterCurrent(),
        requestsCubit.refreshAfterCurrent(),
      ]);
    } else {
      AppNotification.showError(
        message: classroomError(context, result.failureOrNull!),
      );
    }
    if (mounted) {
      setState(() {
        _busyRequestIds.remove(request.id);
        _busyCourseIds.remove(request.courseId);
      });
    }
    return result.isSuccess;
  }

  Future<void> _showRequest(EnrollmentRequestItem request) async {
    var busy = false;
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, update) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: _EnrollmentRequestCard(
              item: request,
              busy: busy,
              onCancel: !request.canCancel
                  ? null
                  : () async {
                      if (busy) return;
                      update(() => busy = true);
                      final cancelled = await _cancelRequest(request);
                      if (!sheetContext.mounted) return;
                      if (cancelled) {
                        Navigator.of(sheetContext).pop();
                      } else {
                        update(() => busy = false);
                      }
                    },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _viewRequest(CourseCatalogItem item) async {
    final id = item.course.requestId;
    if (id == null) return;
    if (!requestsCubit.state.loaded) await requestsCubit.load();
    while (mounted &&
        !requestsCubit.state.items.any((request) => request.id == id) &&
        requestsCubit.state.hasMore &&
        requestsCubit.state.failure == null) {
      await requestsCubit.load(more: true);
    }
    if (!mounted) return;
    final request = requestsCubit.state.items
        .where((request) => request.id == id)
        .firstOrNull;
    if (request != null) {
      await _showRequest(request);
    } else {
      AppNotification.showError(
        message: requestsCubit.state.failure == null
            ? context.l10n.classroomErrorRequestNotFound
            : classroomError(context, requestsCubit.state.failure!),
      );
    }
  }

  Widget _catalogItem(CourseCatalogItem item) => CatalogCourseItem(
    compact:
        _collection == null && MediaQuery.textScalerOf(context).scale(14) <= 21,
    actionPadding: _actionPadding,
    key: ValueKey('availableCourse-${item.course.id}'),
    item: item,
    busy: _busyCourseIds.contains(item.course.id),
    onAction: () => _openCatalogDetail(item),
  );

  Widget _courseItem(StudentCourse course) => EnrolledCourseItem(
    key: ValueKey('enrolledCourse-${course.id}'),
    course: course,
    onTap: () => _openCourse(course),
  );

  Widget _requestItem(EnrollmentRequestItem request) => EnrollmentRequestRow(
    key: ValueKey('enrollmentRequest-${request.id}'),
    request: request,
    onTap: () => _showRequest(request),
  );

  List<Widget> _section<T>({
    required String title,
    required IconData icon,
    Color? accent,
    required ClassroomListState<T> state,
    required ClassroomListCubit<T> controller,
    required List<T> items,
    required Widget Function(T) itemBuilder,
    VoidCallback? onSeeAll,
    Widget? empty,
    Widget? preview,
  }) => [
    SliverToBoxAdapter(
      child: CourseSectionHeading(
        title: title,
        icon: icon,
        accent: accent,
        onSeeAll: onSeeAll,
      ),
    ),
    SliverToBoxAdapter(
      child: AppErrorFeedback(
        message: state.failure == null
            ? null
            : classroomError(context, state.failure!),
        errorIdentity: state.failure,
        child: state.failure == null
            ? const SizedBox.shrink()
            : Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: state.loading ? null : controller.load,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(context.l10n.vocabRetry),
                ),
              ),
      ),
    ),
    if (state.loading && items.isEmpty && !state.loaded)
      const SliverToBoxAdapter(child: NexLingoSkeleton(rows: 1))
    else if (items.isNotEmpty)
      if (preview != null)
        SliverToBoxAdapter(child: preview)
      else
        SliverList.list(children: items.map(itemBuilder).toList())
    else if (empty != null && state.loaded && state.failure == null)
      SliverToBoxAdapter(child: empty),
  ];

  Widget _dashboard() =>
      BlocBuilder<
        ClassroomListCubit<StudentCourse>,
        ClassroomListState<StudentCourse>
      >(
        bloc: cubit,
        builder: (_, courses) =>
            BlocBuilder<
              ClassroomListCubit<EnrollmentRequestItem>,
              ClassroomListState<EnrollmentRequestItem>
            >(
              bloc: requestsCubit,
              builder: (_, requests) =>
                  BlocBuilder<
                    ClassroomListCubit<CourseCatalogItem>,
                    ClassroomListState<CourseCatalogItem>
                  >(
                    bloc: catalogCubit,
                    builder: (context, catalog) {
                      final l = context.l10n;
                      final active = courses.items
                          .where((course) => course.active && !course.isEnded)
                          .toList();
                      final pending = requests.items
                          .where((request) => request.canCancel)
                          .toList();
                      final represented = {
                        ...active.map((course) => course.id),
                        ...requests.items
                            .where(
                              (request) =>
                                  request.canCancel ||
                                  request.status == 'APPROVED',
                            )
                            .map((request) => request.courseId),
                      };
                      final discoveries = catalog.items
                          .where(
                            (item) => !represented.contains(item.course.id),
                          )
                          .take(3)
                          .toList();
                      return NexLingoRefreshIndicator(
                        onRefresh: _refresh,
                        child: CustomScrollView(
                          key: const PageStorageKey('coursesDashboardScroll'),
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                100 + MediaQuery.paddingOf(context).bottom,
                              ),
                              sliver: SliverMainAxisGroup(
                                slivers: [
                                  const SliverToBoxAdapter(
                                    child: CourseDashboardIntro(),
                                  ),
                                  SliverToBoxAdapter(
                                    child: CourseDashboardStats(
                                      learning:
                                          courses.loaded &&
                                              courses.failure == null
                                          ? '${active.length}${courses.hasMore ? '+' : ''}'
                                          : null,
                                      pending:
                                          requests.loaded &&
                                              requests.failure == null
                                          ? '${pending.length}${requests.hasMore ? '+' : ''}'
                                          : null,
                                      discovery:
                                          catalog.loaded &&
                                              catalog.failure == null
                                          ? (catalog.totalElements
                                                    ?.toString() ??
                                                '${catalog.items.length}${catalog.hasMore ? '+' : ''}')
                                          : null,
                                      onLearning: () => _openCollection(
                                        ClassroomCollection.enrolled,
                                      ),
                                      onPending: () => _openCollection(
                                        ClassroomCollection.requests,
                                      ),
                                      onDiscovery: () => _openCollection(
                                        ClassroomCollection.catalog,
                                      ),
                                    ),
                                  ),
                                  ..._section<StudentCourse>(
                                    title: l.classroomMembership,
                                    icon: Icons.menu_book_rounded,
                                    state: courses,
                                    controller: cubit,
                                    items: active.take(2).toList(),
                                    itemBuilder: _courseItem,
                                    empty: ClassroomEmpty(
                                      compact: true,
                                      title: l.classroomEmpty,
                                      description: l.classroomEmptyBody,
                                    ),
                                    preview: CoursePreviewStrip(
                                      key: const ValueKey('enrolledPreview'),
                                      children: active
                                          .take(2)
                                          .map(_courseItem)
                                          .toList(),
                                    ),
                                    onSeeAll:
                                        active.length > 2 ||
                                            courses.hasMore ||
                                            courses.items.any(
                                              (course) => course.isEnded,
                                            )
                                        ? () => _openCollection(
                                            ClassroomCollection.enrolled,
                                          )
                                        : null,
                                  ),
                                  if (active.isEmpty &&
                                      (courses.items.isNotEmpty ||
                                          courses.hasMore))
                                    SliverToBoxAdapter(
                                      child: Align(
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: TextButton.icon(
                                          key: const Key('coursesAllEnrolled'),
                                          onPressed: () => _openCollection(
                                            ClassroomCollection.enrolled,
                                          ),
                                          icon: const Icon(
                                            Icons.history_rounded,
                                            size: 18,
                                          ),
                                          label: Text(l.classroomMembership),
                                        ),
                                      ),
                                    ),
                                  ..._section<CourseCatalogItem>(
                                    title: l.classroomExploreTab,
                                    icon: Icons.explore_outlined,
                                    state: catalog,
                                    controller: catalogCubit,
                                    items: discoveries,
                                    itemBuilder: _catalogItem,
                                    preview: CoursePreviewStrip(
                                      key: const ValueKey('discoveryPreview'),
                                      compact: true,
                                      children: discoveries
                                          .map(_catalogItem)
                                          .toList(),
                                    ),
                                    onSeeAll:
                                        catalog.hasMore ||
                                            catalog.items.length > 3 ||
                                            catalog.items.length >
                                                discoveries.length
                                        ? () => _openCollection(
                                            ClassroomCollection.catalog,
                                          )
                                        : null,
                                    empty: const CourseDiscoveryEmpty(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
            ),
      );

  Widget _collectionBody() => switch (_collection!) {
    ClassroomCollection.catalog => ClassroomListView<CourseCatalogItem>(
      cubit: catalogCubit,
      empty: const CourseDiscoveryEmpty(),
      itemBuilder: (_, item, _) => _catalogItem(item),
    ),
    ClassroomCollection.enrolled => ClassroomListView<StudentCourse>(
      cubit: cubit,
      empty: ClassroomEmpty(
        title: context.l10n.classroomEmpty,
        description: context.l10n.classroomEmptyBody,
      ),
      itemBuilder: (_, course, _) => _courseItem(course),
    ),
    ClassroomCollection.requests => ClassroomListView<EnrollmentRequestItem>(
      cubit: requestsCubit,
      empty: ClassroomEmpty(
        title: context.l10n.classroomRequestsEmpty,
        description: context.l10n.classroomRequestsEmptyBody,
      ),
      itemBuilder: (_, request, _) => _requestItem(request),
    ),
  };

  @override
  void dispose() {
    unawaited(cubit.close());
    unawaited(requestsCubit.close());
    unawaited(catalogCubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.catalogPreview case final initial?) {
      return BlocBuilder<
        ClassroomListCubit<CourseCatalogItem>,
        ClassroomListState<CourseCatalogItem>
      >(
        bloc: catalogCubit,
        builder: (context, state) {
          final item =
              state.items
                  .where((e) => e.course.id == initial.course.id)
                  .firstOrNull ??
              initial;
          final request = _previewRequest;
          return CourseCatalogDetailPage(
            item: item,
            busy: _busyCourseIds.contains(item.course.id),
            request: request,
            onAction: _previewActionBusy
                ? null
                : request != null
                ? () => _runPreviewAction(() => _showRequest(request))
                : switch (item.ctaAction) {
                    'REQUEST_ENROLLMENT' => () => _runPreviewAction(
                      () => _promptEnroll(item.course),
                    ),
                    'VIEW_REQUEST' when item.course.requestId != null =>
                      () => _runPreviewAction(() => _viewRequest(item)),
                    'UPGRADE_PLAN' => () => context.push(AppRoutes.premium),
                    _ => null,
                  },
          );
        },
      );
    }
    final theme = Theme.of(context);
    final title = switch (_collection) {
      ClassroomCollection.enrolled => context.l10n.classroomMembership,
      ClassroomCollection.catalog => context.l10n.classroomExploreTab,
      ClassroomCollection.requests => context.l10n.classroomRequestsTab,
      null => context.l10n.classroomTitle,
    };
    return Scaffold(
      backgroundColor: Color.alphaBlend(
        theme.colorScheme.primary.withValues(alpha: .025),
        theme.colorScheme.surface,
      ),
      appBar: nexLingoAppBar(
        context,
        title: Text(title),
        actions: _collection == null
            ? [
                BlocBuilder<
                  ClassroomListCubit<EnrollmentRequestItem>,
                  ClassroomListState<EnrollmentRequestItem>
                >(
                  bloc: requestsCubit,
                  builder: (context, state) {
                    final count = state.items
                        .where((item) => item.canCancel)
                        .length;
                    return IconButton(
                      key: const Key('courseRequestsAction'),
                      tooltip: context.l10n.coursesRequests,
                      onPressed: () =>
                          _openCollection(ClassroomCollection.requests),
                      icon: Badge(
                        isLabelVisible: count > 0,
                        label: Text('$count${state.hasMore ? '+' : ''}'),
                        child: const Icon(Icons.pending_actions_rounded),
                      ),
                    );
                  },
                ),
              ]
            : null,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Stack(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ContentConstraints.readableMaxWidth,
                ),
                child: _collection == null ? _dashboard() : _collectionBody(),
              ),
            ),
            if (_collection == null && widget.messagesAction != null)
              Positioned.fill(
                child: CourseFloatingChat(
                  keyboardVisible: MediaQuery.viewInsetsOf(context).bottom > 0,
                  onDockChanged: (right) {
                    if (_chatOnRight != right) {
                      setState(() => _chatOnRight = right);
                    }
                  },
                  child: widget.messagesAction!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final class _EnrollmentRequestCard extends StatelessWidget {
  const _EnrollmentRequestCard({
    required this.item,
    required this.busy,
    this.onCancel,
  });
  final EnrollmentRequestItem item;
  final bool busy;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), l = context.l10n;
    return Column(
      key: ValueKey('enrollmentRequestDetails-${item.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.courseName,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            Text(
              enrollmentStatusLabel(context, item.status),
              style: theme.textTheme.labelLarge?.copyWith(
                color: item.status == 'REJECTED'
                    ? theme.colorScheme.error
                    : theme.colorScheme.primary,
              ),
            ),
            if (item.createdAt != null)
              Text(
                l.coursesRequestedOn(
                  DateFormat('dd/MM/yyyy').format(item.createdAt!),
                ),
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
        if (item.teacherName?.isNotEmpty == true) ...[
          const SizedBox(height: 16),
          Text(
            '${l.classroomTeacher}: ${item.teacherName}',
            style: theme.textTheme.bodyMedium,
          ),
        ],
        if (item.message?.isNotEmpty == true) ...[
          const SizedBox(height: 16),
          Text(item.message!, style: theme.textTheme.bodyMedium),
        ],
        if (item.decisionNote?.isNotEmpty == true) ...[
          const SizedBox(height: 16),
          Text(
            item.decisionNote!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (onCancel != null) ...[
          const SizedBox(height: 24),
          TextButton(
            onPressed: busy ? null : onCancel,
            child: busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l.classroomRequestCancel),
          ),
        ],
      ],
    );
  }
}

final class _EnrollRequestSheet extends StatefulWidget {
  const _EnrollRequestSheet({required this.course});
  final AvailableCourse course;

  @override
  State<_EnrollRequestSheet> createState() => _EnrollRequestSheetState();
}

final class _EnrollRequestSheetState extends State<_EnrollRequestSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.course.name,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.space3),
            TextField(
              controller: _controller,
              maxLength: 500,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: l.classroomRequestMessageHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(_controller.text.trim()),
              child: Text(l.classroomRequestSend),
            ),
          ],
        ),
      ),
    );
  }
}

final class ClassroomDetailPage extends StatefulWidget {
  const ClassroomDetailPage({
    required this.useCases,
    required this.courseId,
    required this.assignmentsBuilder,
    required this.onTopic,
    required this.onUpgrade,
    this.chatActionBuilder,
    this.materialId,
    this.initialTab = 0,
    super.key,
  });
  final ClassroomUseCases useCases;
  final int courseId;
  final int? materialId;
  final Widget Function(BuildContext, int) assignmentsBuilder;
  final void Function(BuildContext, int) onTopic;
  final VoidCallback onUpgrade;
  final Widget Function(BuildContext, StudentCourse)? chatActionBuilder;
  final int initialTab;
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
  late final TabController tabs;
  int selected = 0;
  int? selectedMaterial;
  bool accessLost = false;
  AppFailure? accessFailure;

  List<CourseWeekDetail> _weeks = const [];
  bool _loadingWeeks = false;
  bool _loadedWeeks = false;
  AppFailure? _weeksFailure;
  final Set<int> _joiningActivities = <int>{};
  final Map<int, LiveSessionJoinResult> _joinedSessions =
      <int, LiveSessionJoinResult>{};

  CourseLeaderboard? _leaderboard;
  String _leaderboardPeriod = 'COURSE';
  bool _loadingLeaderboard = false;
  bool _loadedLeaderboard = false;
  AppFailure? _leaderboardFailure;

  List<CourseReview> _reviews = const [];
  bool _loadingReviews = false;
  bool _loadedReviews = false;
  AppFailure? _reviewsFailure;

  @override
  void initState() {
    super.initState();
    selected = widget.materialId == null ? widget.initialTab : 2;
    selectedMaterial = widget.materialId;
    tabs = TabController(length: 5, vsync: this, initialIndex: selected)
      ..addListener(_tabChanged);
  }

  void _tabChanged() {
    if (selected == tabs.index) return;
    setState(() => selected = tabs.index);
    _loadTab();
  }

  void _loadTab() {
    if (!_loadedWeeks) unawaited(_loadWeeks());
    if (selected == 2 &&
        (!materials.state.loaded || materials.state.failure != null)) {
      unawaited(materials.load());
    }
    if (selected == 3 && (!_loadedLeaderboard || _leaderboardFailure != null)) {
      unawaited(_loadLeaderboard());
    }
    if (selected == 4 && (!_loadedReviews || _reviewsFailure != null)) {
      unawaited(_loadReviews());
    }
  }

  Future<void> _loadWeeks() async {
    if (_loadingWeeks || !mounted) return;
    setState(() => _loadingWeeks = true);
    final result = await widget.useCases.getWeekDetails(widget.courseId);
    if (!mounted) return;
    setState(() {
      _loadingWeeks = false;
      _loadedWeeks = true;
      _weeksFailure = result.failureOrNull;
      if (result.isSuccess) {
        _weeks = result.dataOrNull ?? const [];
      }
    });
    _checkAccess(result.failureOrNull);
  }

  Future<void> _joinLive(CourseWeekActivity activity) async {
    if (_joiningActivities.contains(activity.id) ||
        detail.state.course?.isEnded == true ||
        activity.liveStatus != 'LIVE_NOW') {
      return;
    }
    setState(() => _joiningActivities.add(activity.id));
    final result = await widget.useCases.joinLiveSession(
      widget.courseId,
      activity.id,
    );
    if (!mounted) return;
    setState(() => _joiningActivities.remove(activity.id));
    if (result.isFailure) {
      AppNotification.showError(
        message: classroomError(context, result.failureOrNull!),
      );
      return;
    }
    final joined = result.dataOrNull!;
    setState(() => _joinedSessions[activity.id] = joined);
    final uri = Uri.tryParse(joined.meetingUrl);
    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty) {
      await _openExternalLink(uri);
    }
    if (mounted) await _loadWeeks();
  }

  Future<void> _openExternalLink(Uri uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Ignore platform channel errors in test or unsupported environments.
    }
  }

  Future<void> _loadLeaderboard({String? period}) async {
    final targetPeriod = period ?? _leaderboardPeriod;
    if (_loadingLeaderboard || !mounted) return;
    setState(() {
      _leaderboardPeriod = targetPeriod;
      _loadingLeaderboard = true;
      _leaderboardFailure = null;
    });
    final weekId = targetPeriod == 'WEEK' && _weeks.isNotEmpty
        ? _weeks.last.id
        : null;
    final result = await widget.useCases.getLeaderboard(
      widget.courseId,
      period: targetPeriod,
      weekId: weekId,
    );
    if (!mounted) return;
    setState(() {
      _loadingLeaderboard = false;
      _loadedLeaderboard = true;
      _leaderboard = result.dataOrNull ?? _leaderboard;
      _leaderboardFailure = result.failureOrNull;
    });
  }

  Future<void> _loadReviews() async {
    if (_loadingReviews || !mounted) return;
    setState(() {
      _loadingReviews = true;
      _reviewsFailure = null;
    });
    final result = await widget.useCases.getReviews(widget.courseId);
    if (!mounted) return;
    setState(() {
      _loadingReviews = false;
      _loadedReviews = true;
      _reviews = result.dataOrNull ?? _reviews;
      _reviewsFailure = result.failureOrNull;
    });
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
        _weeks = const [];
        _loadedWeeks = false;
        _joinedSessions.clear();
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
                if (!state.loading &&
                    state.failure == null &&
                    state.course != null) {
                  _loadTab();
                }
              },
              builder: (context, state) => AppErrorFeedback(
                message:
                    (state.failure ?? accessFailure ?? _weeksFailure) == null
                    ? null
                    : classroomError(
                        context,
                        (state.failure ?? accessFailure ?? _weeksFailure)!,
                      ),
                errorIdentity: state.failure ?? accessFailure ?? _weeksFailure,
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
                                child: _CourseHeader(
                                  course: state.course!,
                                  chatAction: widget.chatActionBuilder?.call(
                                    context,
                                    state.course!,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: ContentConstraints.readableMaxWidth,
                                ),
                                child: _buildLiveSessions(context),
                              ),
                            ),
                          ),
                          SliverOverlapAbsorber(
                            handle:
                                NestedScrollView.sliverOverlapAbsorberHandleFor(
                                  context,
                                ),
                            sliver: PinnedHeaderSliver(
                              child: ColoredBox(
                                color: Theme.of(context).colorScheme.surface,
                                child: _ClassroomTabs(controller: tabs),
                              ),
                            ),
                          ),
                        ],
                        body: Padding(
                          padding: const EdgeInsets.only(
                            top: _ClassroomTabs.extent,
                          ),
                          child: switch (selected) {
                            1 => _buildRoadmapOrSyllabus(context),
                            2 => _materials(context),
                            3 => _buildLeaderboardTab(context),
                            4 => _buildReviewsTab(context),
                            _ => widget.assignmentsBuilder(
                              context,
                              widget.courseId,
                            ),
                          },
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLiveSessions(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final activities =
        [
          for (final week in _weeks)
            ...week.activities.where(
              (activity) =>
                  activity.isLiveSession &&
                  (activity.liveStatus == 'LIVE_NOW' ||
                      activity.liveStatus == 'UPCOMING'),
            ),
        ]..sort((a, b) {
          final live = (a.liveStatus == 'LIVE_NOW' ? 0 : 1).compareTo(
            b.liveStatus == 'LIVE_NOW' ? 0 : 1,
          );
          if (live != 0) return live;
          final aTime = a.exactStartsAt, bTime = b.exactStartsAt;
          if (aTime == null) return bTime == null ? a.id.compareTo(b.id) : 1;
          if (bTime == null) return -1;
          return aTime.compareTo(bTime);
        });
    return Padding(
      key: const ValueKey('courseLiveSessions'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.videocam_outlined, color: colors.primary, size: 22),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l.classroomLiveSessions,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              TextButton.icon(
                key: const ValueKey('liveSessionsHistory'),
                onPressed: _loadedWeeks && !accessLost
                    ? _showLiveHistory
                    : null,
                icon: const Icon(Icons.history_rounded, size: 18),
                label: Text(l.classroomLiveHistory),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          if (!_loadedWeeks)
            const NexLingoSkeleton(
              key: ValueKey('liveSessionsLoading'),
              rows: 1,
            )
          else if (activities.isEmpty && _weeksFailure != null)
            TextButton.icon(
              onPressed: _loadingWeeks ? null : _loadWeeks,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l.vocabRetry),
            )
          else if (activities.isEmpty)
            Padding(
              padding: const EdgeInsets.only(
                left: 22 + AppSpacing.space2,
                bottom: AppSpacing.space1,
              ),
              child: Text(
                l.classroomNoUpcomingLiveSessions,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            )
          else
            for (final activity in activities.take(1))
              Padding(
                key: ValueKey(activity.id),
                padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                child: _WeekActivityCard(
                  activity: activity,
                  courseId: widget.courseId,
                  readOnly: detail.state.course?.isEnded == true,
                  joining: _joiningActivities.contains(activity.id),
                  joinedResult: _joinedSessions[activity.id],
                  onJoinLive: () => _joinLive(activity),
                  onMaterial: _material,
                  onTopic: (id) => widget.onTopic(context, id),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _showLiveHistory() async {
    final history =
        [
          for (final week in _weeks)
            ...week.activities.where(
              (activity) =>
                  activity.isLiveSession &&
                  (activity.liveStatus == 'COMPLETED' ||
                      activity.liveStatus == 'CANCELLED'),
            ),
        ]..sort((a, b) {
          final aTime = a.exactStartsAt, bTime = b.exactStartsAt;
          if (aTime == null) return bTime == null ? b.id.compareTo(a.id) : 1;
          if (bTime == null) return -1;
          return bTime.compareTo(aTime);
        });
    await showNexLingoBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .7,
          child: ListView(
            key: const ValueKey('liveSessionsHistoryList'),
            padding: const EdgeInsets.all(AppSpacing.space4),
            children: [
              Text(
                context.l10n.classroomLiveHistory,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.space4),
              if (history.isEmpty) Text(context.l10n.classroomLiveHistoryEmpty),
              for (final activity in history)
                _WeekActivityCard(
                  activity: activity,
                  courseId: widget.courseId,
                  readOnly: true,
                  joining: false,
                  joinedResult: _joinedSessions[activity.id],
                  onJoinLive: () {},
                  onMaterial: (_) {},
                  onTopic: (_) {},
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoadmapOrSyllabus(BuildContext context) {
    final l = context.l10n;
    final roadmapWeeks = _weeks
        .where(
          (week) => week.activities.any((activity) => !activity.isLiveSession),
        )
        .toList(growable: false);
    if (_weeks.isNotEmpty || _loadedWeeks || _loadingWeeks) {
      return NexLingoRefreshIndicator(
        onRefresh: _loadWeeks,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          itemCount: roadmapWeeks.isEmpty ? 1 : roadmapWeeks.length,
          itemBuilder: (context, index) => roadmapWeeks.isEmpty
              ? !_loadedWeeks
                    ? const NexLingoSkeleton(rows: 3)
                    : Column(
                        children: [
                          ClassroomEmpty(
                            title: _weeksFailure == null
                                ? l.classroomNoSyllabus
                                : l.classroomLoadError,
                          ),
                          if (_weeksFailure != null)
                            TextButton.icon(
                              onPressed: _loadingWeeks ? null : _loadWeeks,
                              icon: const Icon(Icons.refresh),
                              label: Text(l.vocabRetry),
                            ),
                        ],
                      )
              : Center(
                  key: ValueKey(roadmapWeeks[index].id),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: ContentConstraints.readableMaxWidth,
                    ),
                    child: CourseCurriculumWeek(
                      week: roadmapWeeks[index],
                      onAssignment: (id) => context.push(
                        RoundLocations.assignment(widget.courseId, id),
                      ),
                      onMaterial: _material,
                      onTopic: (id) => widget.onTopic(context, id),
                    ),
                  ),
                ),
        ),
      );
    }
    return ClassroomListView(
      cubit: syllabus,
      empty: ClassroomEmpty(title: l.classroomNoSyllabus),
      itemBuilder: (context, lesson, index) => _LessonTile(
        lesson: lesson,
        showWeek:
            index == 0 || syllabus.state.items[index - 1].week != lesson.week,
        onMaterial: _material,
        onTopic: (id) => widget.onTopic(context, id),
      ),
    );
  }

  Widget _buildLeaderboardTab(BuildContext context) {
    final l = context.l10n;
    final data = _leaderboard;
    return NexLingoRefreshIndicator(
      onRefresh: _loadLeaderboard,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ContentConstraints.readableMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ChoiceChip(
                        label: Text(l.classroomLeaderboardCourse),
                        selected: _leaderboardPeriod == 'COURSE',
                        onSelected: (_) => _loadLeaderboard(period: 'COURSE'),
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      ChoiceChip(
                        label: Text(l.classroomLeaderboardWeek),
                        selected: _leaderboardPeriod == 'WEEK',
                        onSelected: (_) => _loadLeaderboard(period: 'WEEK'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  if (_loadingLeaderboard && data == null)
                    const NexLingoSkeleton(rows: 4)
                  else if (data == null ||
                      (data.topThree.isEmpty && data.rankings.isEmpty))
                    ClassroomLeaderboardEmpty(
                      title: l.classroomLeaderboardEmpty,
                      description: l.leaderboardNoResultsBody,
                    )
                  else ...[
                    for (final entry
                        in data.rankings.isNotEmpty
                            ? data.rankings
                            : data.topThree)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.space2,
                        ),
                        child: CourseLeaderboardRow(entry: entry),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsTab(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return NexLingoRefreshIndicator(
      onRefresh: _loadReviews,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ContentConstraints.readableMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_loadingReviews && _reviews.isEmpty)
                    const NexLingoSkeleton(rows: 3)
                  else if (_reviews.isEmpty)
                    ClassroomEmpty(title: l.classroomReviewsEmpty)
                  else
                    for (final review in _reviews)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.space3,
                        ),
                        child: NexLingoCard(
                          level: NexLingoCardLevel.standard,
                          borderRadius: BorderRadius.circular(AppRadius.xLarge),
                          border: BorderSide(
                            color: theme.colorScheme.outlineVariant.withValues(
                              alpha: .5,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.space4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${review.periodType} ${review.periodIndex ?? ''}'
                                            .trim(),
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                    if (review.overallRating != null)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.star_rounded,
                                            size: 18,
                                            color: Color(0xFFF59E0B),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${review.overallRating}/5',
                                            style: theme.textTheme.labelLarge
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                                if (review.reviewerName != null) ...[
                                  const SizedBox(height: AppSpacing.space1),
                                  Text(
                                    '${l.classroomTeacher}: ${review.reviewerName}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                                if (review.commentText?.isNotEmpty == true) ...[
                                  const SizedBox(height: AppSpacing.space2),
                                  Text(
                                    review.commentText!,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                                if (review.skillRatings.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.space2),
                                  Wrap(
                                    spacing: AppSpacing.space2,
                                    runSpacing: AppSpacing.space1,
                                    children: [
                                      for (final entry
                                          in review.skillRatings.entries)
                                        Chip(
                                          visualDensity: VisualDensity.compact,
                                          label: Text(
                                            '${entry.key}: ${entry.value}/5',
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                                if (review.commentAudioUrl != null) ...[
                                  const SizedBox(height: AppSpacing.space2),
                                  TextButton.icon(
                                    onPressed: () {
                                      final uri = Uri.tryParse(
                                        review.commentAudioUrl!,
                                      );
                                      if (uri != null) {
                                        unawaited(_openExternalLink(uri));
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.volume_up_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Audio'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ],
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

final class _WeekActivityCard extends StatelessWidget {
  const _WeekActivityCard({
    required this.activity,
    required this.courseId,
    required this.joining,
    required this.onJoinLive,
    required this.onMaterial,
    required this.onTopic,
    this.joinedResult,
    this.readOnly = false,
  });

  final CourseWeekActivity activity;
  final bool readOnly;
  final int courseId;
  final bool joining;
  final LiveSessionJoinResult? joinedResult;
  final VoidCallback onJoinLive;
  final ValueChanged<int> onMaterial;
  final ValueChanged<int> onTopic;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final attended =
        activity.userAttended ||
        joinedResult?.attendanceStatus == 'ATTENDED' ||
        joinedResult?.attendanceStatus == 'ON_TIME' ||
        joinedResult?.attendanceStatus == 'LATE';
    return NexLingoCard(
      level: NexLingoCardLevel.standard,
      borderRadius: BorderRadius.circular(AppRadius.large),
      border: BorderSide(color: colors.outlineVariant.withValues(alpha: .5)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  activity.isLiveSession
                      ? Icons.videocam_outlined
                      : activity.hasAssignment
                      ? Icons.assignment_outlined
                      : Icons.menu_book_outlined,
                  size: 20,
                  color: colors.primary,
                ),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Text(
                    activity.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (attended)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A).withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      joinedResult?.attendanceStatus == 'LATE'
                          ? l.classroomAttendanceLate
                          : l.classroomAttendanceAttended,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF16A34A),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            if (activity.note?.isNotEmpty == true) ...[
              const SizedBox(height: AppSpacing.space1),
              Text(activity.note!, style: theme.textTheme.bodySmall),
            ],
            if (activity.effectiveDeadlineAt != null) ...[
              const SizedBox(height: AppSpacing.space1),
              ClassroomMetadata(
                icon: Icons.schedule_rounded,
                text:
                    DateFormat.yMMMd(
                      Localizations.localeOf(context).toLanguageTag(),
                    ).add_Hm().format(
                      activity.effectiveDeadlineAt!.toUtc().add(
                        const Duration(hours: 7),
                      ),
                    ),
              ),
            ],
            if (activity.isLiveSession) ...[
              const SizedBox(height: AppSpacing.space2),
              Text(switch (activity.liveStatus) {
                'LIVE_NOW' => l.classroomLiveOngoing,
                'COMPLETED' => l.classroomLiveEnded,
                'CANCELLED' => l.classroomLiveCancelled,
                _ => l.classroomLiveUpcoming,
              }, style: theme.textTheme.labelMedium),
              if (activity.exactStartsAt != null)
                Text(
                  '${DateFormat('dd/MM/yyyy HH:mm').format(activity.exactStartsAt!.toUtc().add(const Duration(hours: 7)))} (UTC+7)',
                  style: theme.textTheme.bodySmall,
                )
              else if (activity.liveStartsAt case final time?)
                Text(
                  '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} (UTC+7)',
                  style: theme.textTheme.bodySmall,
                ),
            ],
            if (joinedResult?.studyMinutes != null) ...[
              const SizedBox(height: AppSpacing.space1),
              ClassroomMetadata(
                icon: Icons.timer_outlined,
                text: l.classroomStudyMinutes(joinedResult!.studyMinutes!),
              ),
            ],
            const SizedBox(height: AppSpacing.space2),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space1,
              children: [
                if (activity.isLiveSession)
                  FilledButton.tonalIcon(
                    key: ValueKey('joinLive-${activity.id}'),
                    onPressed:
                        joining || readOnly || activity.liveStatus != 'LIVE_NOW'
                        ? null
                        : onJoinLive,
                    icon: joining
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.videocam_rounded, size: 18),
                    label: Text(l.classroomJoinLive),
                  )
                else if (activity.hasAssignment &&
                    activity.assignmentId == null)
                  Text(
                    l.classroomAssignmentComingSoon,
                    style: theme.textTheme.labelMedium,
                  )
                else if (activity.hasAssignment &&
                    activity.assignmentId != null)
                  FilledButton.tonalIcon(
                    onPressed: () => context.push(
                      RoundLocations.assignment(
                        courseId,
                        activity.assignmentId!,
                      ),
                    ),
                    icon: const Icon(Icons.assignment_outlined, size: 18),
                    label: Text(l.roundAssignments),
                  )
                else if (activity.activityType == 'VOCABULARY' &&
                    activity.refId != null)
                  TextButton.icon(
                    onPressed: () => onTopic(activity.refId!),
                    icon: const Icon(Icons.style_outlined, size: 18),
                    label: Text(l.classroomRelatedTopics),
                  ),
                for (final matId in activity.materialIds)
                  TextButton.icon(
                    onPressed: () => onMaterial(matId),
                    icon: const Icon(Icons.attach_file, size: 18),
                    label: Text(l.classroomAttachment),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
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
  const _CourseHeader({required this.course, this.chatAction});
  final StudentCourse course;
  final Widget? chatAction;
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
              if (course.isEnded) ...[
                Container(
                  key: const Key('classroomAlumniBanner'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space3,
                    vertical: AppSpacing.space2,
                  ),
                  margin: const EdgeInsets.only(bottom: AppSpacing.space3),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.history_edu_rounded,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Expanded(
                        child: Text(
                          context.l10n.classroomAlumniBanner,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (course.teacherName != null) ...[
                          const SizedBox(height: AppSpacing.space2),
                          ClassroomMetadata(
                            icon: Icons.person_outline_rounded,
                            text:
                                '${context.l10n.classroomTeacher}: ${course.teacherName}',
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (chatAction != null) ...[
                    const SizedBox(width: AppSpacing.space3),
                    chatAction!,
                  ],
                ],
              ),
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
  // The 48dp TabBar and its two 1dp borders also reserve inner-scroll clearance.
  static const double extent = kMinInteractiveDimension + 2;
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
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withValues(alpha: .5),
              ),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.shadow.withValues(alpha: .07),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space1),
            child: TabBar(
              key: const Key('classroomTabs'),
              controller: controller,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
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
                Tab(height: 46, text: l.classroomLeaderboardTab),
                Tab(height: 46, text: l.classroomReviewsTab),
              ],
            ),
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
                      TutorMaterialAction(
                        materialId: item.id,
                        aiStatus: item.aiStatus,
                      ),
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

Future<bool> showAssignmentExtensionSheet(
  BuildContext context, {
  required ClassroomUseCases useCases,
  required WordAssignment assignment,
}) async {
  final l = context.l10n;
  final result = await showModalBottomSheet<(DateTime, String)>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) =>
        _AssignmentExtensionSheet(assignment: assignment),
  );
  if (result == null || !context.mounted) return false;
  final response = await useCases.requestAssignmentExtension(
    assignment.courseId,
    assignment.id,
    requestedDeadline: result.$1,
    reason: result.$2,
  );
  if (!context.mounted) return false;
  if (response.isFailure) {
    AppNotification.showError(
      message: classroomError(context, response.failureOrNull!),
    );
    return false;
  }
  AppNotification.showSuccess(message: l.classroomExtensionSuccess);
  return true;
}

final class _AssignmentExtensionSheet extends StatefulWidget {
  const _AssignmentExtensionSheet({required this.assignment});
  final WordAssignment assignment;

  @override
  State<_AssignmentExtensionSheet> createState() =>
      _AssignmentExtensionSheetState();
}

final class _AssignmentExtensionSheetState
    extends State<_AssignmentExtensionSheet> {
  final _reasonController = TextEditingController();
  late DateTime _requestedDate =
      (widget.assignment.effectiveDeadline ?? DateTime.now()).add(
        const Duration(days: 3),
      );

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.classroomExtensionRequest,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            widget.assignment.title,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.space3),
          OutlinedButton.icon(
            onPressed: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: _requestedDate.isAfter(now)
                    ? _requestedDate
                    : now.add(const Duration(days: 1)),
                firstDate: now,
                lastDate: now.add(const Duration(days: 90)),
              );
              if (picked != null && mounted) {
                setState(() {
                  _requestedDate = DateTime(
                    picked.year,
                    picked.month,
                    picked.day,
                    23,
                    59,
                  );
                });
              }
            },
            icon: const Icon(Icons.event_outlined, size: 18),
            label: Text(classroomDate(context, _requestedDate)),
          ),
          const SizedBox(height: AppSpacing.space3),
          TextField(
            controller: _reasonController,
            maxLength: 300,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: l.classroomExtensionReasonHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.space3),
          FilledButton(
            onPressed: () => Navigator.of(
              context,
            ).pop((_requestedDate, _reasonController.text.trim())),
            child: Text(l.classroomRequestSend),
          ),
        ],
      ),
    );
  }
}
