import 'package:bloc_test/bloc_test.dart';
import 'package:fasomo/app/night_alarms.dart';
import 'package:fasomo/core/location/city_catalog.dart';
import 'package:fasomo/core/location/geo_point.dart';
import 'package:fasomo/core/theme/app_theme.dart';
import 'package:fasomo/features/home/domain/sky_scene_builder.dart';
import 'package:fasomo/features/home/presentation/bloc/sky_bloc.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSkyBloc extends MockBloc<SkyEvent, SkyState> implements SkyBloc;

void main() {
  late _MockSkyBloc sky;

  Future<void> pump(WidgetTester tester, GeoPoint location) async {
    sky = _MockSkyBloc();
    when(() => sky.state).thenReturn(
      SkyState(scene: buildSkyScene(DateTime.utc(2027, 2, 8, 20), location)),
    );
    await tester.pumpWidget(
      BlocProvider<SkyBloc>.value(
        value: sky,
        child: MaterialApp(
          theme: buildAppTheme(Brightness.light),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(body: LocationNotice()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('says whose times they are, and sets the location', (
    tester,
  ) async {
    await pump(tester, GeoPoint.makkah);
    expect(
      find.text('Times for Makkah until you set your location'),
      findsOneWidget,
    );

    await tester.tap(find.text('Set your location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use my location'));
    await tester.pumpAndSettle();
    verify(() => sky.add(const SkyDeviceLocationRequested())).called(1);
  });

  testWidgets('is gone once the user has set one', (tester) async {
    await pump(tester, GeoPoint.fromCity(CityCatalog.byId('EG:Cairo')!));
    expect(find.byType(Text), findsNothing);
  });
}
