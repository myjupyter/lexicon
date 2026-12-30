import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/theme_preference.dart';

sealed class ThemeEvent {
  const ThemeEvent();
}

final class ThemeRequested extends ThemeEvent {
  const ThemeRequested();
}

final class ThemeSelected extends ThemeEvent {
  const ThemeSelected(this.preference);

  final ThemePreference preference;
}

class ThemeBloc extends Bloc<ThemeEvent, ThemePreference> {
  ThemeBloc(this._settings) : super(ThemePreference.system) {
    on<ThemeRequested>(
      (event, emit) async => emit(await _settings.themePreference()),
    );
    on<ThemeSelected>((event, emit) async {
      emit(event.preference);
      await _settings.setThemePreference(event.preference);
    });
  }

  final SettingsRepository _settings;
}
