import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import '../domain/roadmap_history.dart';

final class RoadmapHistoryRepositoryImpl implements RoadmapHistoryRepository {
  const RoadmapHistoryRepositoryImpl(this._dio, this._tokens);
  final Dio _dio;
  final TokenManager _tokens;
  Future<Result<T>> _read<T>(String path, T Function(Object?) map) async {
    final revision = _tokens.sessionRevision;
    try {
      final response = await _dio.get<Map<String, dynamic>>(path);
      if (revision != _tokens.sessionRevision) {
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.unauthorized,
            message: 'Session changed',
          ),
        );
      }
      final body = response.data;
      if (body?['success'] != true || body?['data'] == null) {
        throw const FormatException('Invalid roadmap history');
      }
      return Result.success(map(body!['data']));
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  static RoadmapVersion summary(Object? value) {
    final j = value as Map<String, dynamic>;
    return RoadmapVersion(
      version: (j['version'] as num).toInt(),
      current: j['current'] == true,
      cefrLevel: j['cefrLevel'] as String?,
      generatedAt: DateTime.tryParse('${j['generatedAt']}'),
      progressPercent: (j['progressPercent'] as num?)?.toDouble(),
      completedModules: (j['completedModules'] as num?)?.toInt(),
      totalModules: (j['totalModules'] as num?)?.toInt(),
    );
  }

  @override
  Future<Result<List<RoadmapVersion>>> versions() => _read(
    '/api/v1/onboarding/roadmap/history',
    (j) => List.unmodifiable((j as List).map(summary)),
  );
  @override
  Future<Result<HistoricalRoadmap>> version(
    int version,
  ) => _read('/api/v1/onboarding/roadmap/history/$version', (value) {
    final j = value as Map<String, dynamic>;
    final info = summary(j['summary']);
    if (info.version != version) {
      throw const FormatException('Roadmap version mismatch');
    }
    final dto = OnboardingRoadmapDto.fromJson(
      j['roadmap'] as Map<String, dynamic>,
    );
    final stored = (j['modules'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    return HistoricalRoadmap(
      summary: info,
      roadmap: OnboardingRoadmap(
        cefrLevel: dto.cefrLevel,
        totalWeeks: dto.totalWeeks,
        milestones: dto.milestones
            .map(
              (m) => OnboardingMilestone(
                weekNumber: m.weekNumber,
                title: m.title,
                description: m.description,
                modules: m.modules
                    .map((module) {
                      final snapshots = stored.where(
                        (s) =>
                            s['weekNumber'] == m.weekNumber &&
                            s['moduleKey'] == module.moduleKey,
                      );
                      final snapshot = snapshots.firstOrNull;
                      return OnboardingRoadmapModule(
                        type: module.type,
                        title: module.title,
                        moduleKey: module.moduleKey,
                        itemCount: module.itemCount,
                        doneCount: (snapshot?['doneCount'] as num?)?.toInt(),
                        totalCount: (snapshot?['totalCount'] as num?)?.toInt(),
                      );
                    })
                    .toList(growable: false),
              ),
            )
            .toList(growable: false),
      ),
    );
  });
}
