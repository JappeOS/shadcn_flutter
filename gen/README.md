Code generators for shadcn_flutter.

## Material icon lookup

From the repository root, install generator dependencies once:

```sh
cd gen
dart pub get
cd ..
```

Generate the committed `lib/src/icons/material_icons.dart` map:

```sh
dart run gen/bin/material_icons_generator.dart
```

The generator reads Flutter's `Icons` class from the SDK resolved by the root
`.dart_tool/package_config.json` (created by `flutter pub get`). To select an SDK
explicitly, pass `--flutter-sdk /path/to/flutter`. Regenerate when updating Flutter;
the generated constants must exist in the Flutter versions you support.

The public library exports `kMaterialIcons`, a constant map using exact Flutter
names, including style suffixes and deprecated aliases:

```dart
final icon = kMaterialIcons['home_outlined'] ?? Icons.help_outline;
```

Unknown names return null. Referencing the full map retains all mapped glyphs
during icon tree shaking, increasing the bundled font size compared with a small
application-specific map.
