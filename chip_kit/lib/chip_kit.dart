/// Generic, reusable chip toolkit.
///
/// One geometry engine instead of a `Container` per call site:
///
/// * [ChipKitMetrics] — a chip design's own measurements, handed in by the
///   host. A second, eighth chip geometry is a new value here, never a new
///   widget in this package.
/// * [ChipKitChip] — the one chip primitive: `Material` + `InkWell` +
///   `Semantics`.
/// * [ChipKitChoiceGroup] — single choice out of an open-ended list.
///
/// Everything is themed from the ambient `ColorScheme`, so the kit needs no
/// setup. Text and copy are the host's own — nothing here invents a label.
library;

export 'src/chip_kit_chip.dart';
export 'src/chip_kit_groups.dart';
export 'src/chip_kit_metrics.dart';
