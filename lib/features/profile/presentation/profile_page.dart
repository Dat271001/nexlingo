import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';

final class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profileTitle)),
      body: Center(
        child: BlocBuilder<SessionBloc, SessionState>(
          builder: (context, state) {
            final user = state is SessionAuthenticated ? state.user : null;
            return Text(user?.email ?? context.l10n.profileTitle);
          },
        ),
      ),
    );
  }
}
