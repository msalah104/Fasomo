import 'package:fasomo/core/presentation/location/city_picker_page.dart';
import 'package:fasomo/core/presentation/location/location_choice_sheet.dart';
import 'package:fasomo/features/home/presentation/bloc/sky_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Asks for the user's location, from the device or a list of cities, and
/// gives it to the [SkyBloc] above [context].
Future<void> changeLocation(BuildContext context) async {
  final bloc = context.read<SkyBloc>();
  final choice = await LocationChoiceSheet.show(context);
  if (!context.mounted) return;
  switch (choice) {
    case LocationChoice.device:
      bloc.add(const SkyDeviceLocationRequested());
    case LocationChoice.city:
      await pickCity(context);
    case null:
      break;
  }
}

/// The city half of [changeLocation].
Future<void> pickCity(BuildContext context) async {
  final bloc = context.read<SkyBloc>();
  final location = bloc.state.scene.location;
  final city = await CityPickerPage.show(
    context,
    selected: location.isApproximate ? null : location.city,
  );
  if (city != null) bloc.add(SkyCityChosen(city));
}
