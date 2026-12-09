import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

final class FinalAssessmentScope extends StatelessWidget {
  const FinalAssessmentScope({
    required this.repository,
    required this.onboarding,
    required this.child,
    super.key,
  });
  final FinalAssessmentRepository? repository;
  final OnboardingRepository onboarding;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      BlocSelector<SessionBloc, SessionState, String?>(
        selector: (state) =>
            state is SessionAuthenticated ? state.user.id : null,
        builder: (context, account) => account == null || repository == null
            ? child
            : BlocProvider(
                key: ValueKey('final-assessment-$account'),
                create: (_) => FinalAssessmentCubit(repository!, onboarding),
                child: child,
              ),
      );
}
