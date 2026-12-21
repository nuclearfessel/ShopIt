# timeit_ds

Coded design system for **TimeIt** (Flutter). Foundations tokens + Components.

```dart
import 'package:timeit_ds/timeit_ds.dart';

TimeItButton(label: 'Create timer', onPressed: () {});
TimeItPhaseChip(phase: TimeItPhase.work, onPressed: () {});
```

## Components ↔ Figma

| Flutter | Figma node | Contract |
| --- | --- | --- |
| `TimeItButton` | Button / Filled `3:55` (+ Outlined/Text) | `Button.contract.json` |
| `TimeItIconButton` | Icon Button `3:56` | `IconButton.contract.json` |
| `TimeItFabExtended` | FAB / Extended `8:522` | `FabExtended.contract.json` |
| `TimeItSwitch` | Switch `8:567` | `Switch.contract.json` |
| `TimeItTextLink` | Text Link `8:543` | `TextLink.contract.json` |
| `TimeItPhaseChip` | Phase Chip `1:172` | `PhaseChip.contract.json` |
| `TimeItCard` | Card / Surface `1:149` | `Card.contract.json` |
| `TimeItTextField` | Text Field `1:156` | `TextField.contract.json` |
| `TimeItTimerDigits` | Timer Digits `1:161` | `TimerDigits.contract.json` |
| `TimeItPhaseBand` | Phase Band `1:173` | `PhaseBand.contract.json` |
| `TimeItAppBar` | App Bar `1:191` | `AppBar.contract.json` |
| `TimeItSegmented` | Segmented Control `1:193` | `SegmentedControl.contract.json` |

Contracts are **`opsStatus: accepted`** and paired to Figma node IDs. The Flutter app depends on this package via path.

## Review gallery

Small Flutter app to review components on device/emulator before accepting contracts:

```bash
cd packages/timeit_ds/gallery
flutter run -d windows
# or: flutter run -d chrome
```

(Gallery supports Windows/web for local review. Product TimeIt stays iOS/Android only.)

Home lists accepted component screens. Open each and compare to Figma Components.

## Foundations

See `lib/src/tokens/` and `lib/src/tokens/SOURCE.md`.

## Ops

```bash
npm run check
```

Product **New!** / **Go!** still ship the TimeIt app. DS Check! when operating this package.
