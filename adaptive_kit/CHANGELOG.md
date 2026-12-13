# Changelog

## 1.0.1

### Fixed

- `Adaptive.shouldUseTabletLayout` used `>` while `isTablet` uses `>=`, so a portrait screen exactly at the phone breakpoint (600dp) was a tablet that got the phone layout.
