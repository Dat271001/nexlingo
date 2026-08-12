import 'package:injectable/injectable.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';

/// Injectable module for pronunciation feature third-party dependencies.
@module
abstract class PronunciationModule {
  @lazySingleton
  AudioRecorder get audioRecorder => AudioRecorder();

  @lazySingleton
  AudioPlayer get audioPlayer => AudioPlayer();
}
