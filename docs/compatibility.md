# Silica compatibility status
Baseline source: device `defaultuser@192.168.0.64` `/usr/lib/qt5/qml/Sailfish/Silica` (Qt5). Snapshotted into `docs/device-silica/`.
State checked on master c922355 (6.1.1 + #73-#76, #78-#82), 2026-12-27.

## Base / dependencies
- **Primary base:** NemoMobile components in `~/work/nemomobile/qtquickcontrols-nemo/` (`Nemo`, `Nemo.Controls`): e.g. `Theme`/`NemoTheme`, `NemoWindow`, `NemoPage`, and Nemo control implementations. Kremnium currently builds on these (e.g. `KremniumTheme` wraps Nemo `Theme`, `ApplicationWindow` uses `KremniumWindow`, `Page` extends `NemoPage`).
- **Strategy:** map Silica APIs/behavior onto Nemo primitives where possible; implement Silica-specific types, properties, signals, attached objects, and interactions in Kremnium where Nemo does not provide parity. Track Nemo gaps that block Silica compatibility.
- **Mapping:** see `docs/silica-nemo-mapping.md` for Nemo API inventory and per-component/type Silica→Nemo mapping (Map / Extend / Implement / Gap).
- **API catalog:** see `docs/silica-api-catalog.md` (parsed from `docs/device-silica/plugins.qmltypes`) for per-component properties, signals, methods, enums and their status in Kremnium.
- **App corpus:** see `docs/app-corpus.md` for target Sailfish apps on device used to drive/prioritize M1+ validation.

## How the status was checked
- QML types: each of the 86 names of the device `qmldir` was created with `import Sailfish.Silica 1.0` in an offscreen
  `qml6` run against an installed Kremnium build. "Loads" says the type exists; it says nothing about its API or looks.
- C++ types: every property, signal, method and enum value of `docs/device-silica/plugins.qmltypes` was looked up on a
  Kremnium instance (`name in object`). A private C++ base that Silica uses inside a public QML type is checked on that
  QML type: `Window` on `ApplicationWindow`, `PageStackBase` on `ApplicationWindow.pageStack`, `TextBaseItem` on
  `TextField`, `HighlightImageBase` on `HighlightImage`.
- Not checkable from the snapshot: the API of the Silica QML types (`Button.qml`, `PageStack.qml` and so on). The
  snapshot has only their names, not their sources.

## Summary
- Device qmldir types/singletons: **86**
- Load in Kremnium: **74** (73 types + the `Remorse` singleton)
- Missing in Kremnium: **12**
- C++ members of `plugins.qmltypes` present: **152 of 551** properties, signals and methods; **78 of 226** enum values
- Public C++ types (`Sailfish.Silica/*`): **28 of 42** present

## QML types (device qmldir)

### Load in Kremnium (API parity not checked)
- [x] `AddAnimation`
- [x] `ApplicationWindow`
- [x] `BackgroundItem`
- [x] `BusyIndicator`
- [x] `BusyLabel`
- [x] `Button`
- [x] `ColorPickerPage`
- [x] `ComboBox`
- [x] `ContextMenu`
- [x] `CoverBackground`
- [x] `CoverPlaceholder`
- [x] `DatePicker`
- [x] `DatePickerDialog`
- [x] `DetailItem`
- [x] `Dialog`
- [x] `DialogHeader`
- [x] `DockedPanel`
- [x] `Drawer`
- [x] `ExpandingSection`
- [x] `ExpandingSectionGroup`
- [x] `FadeAnimation`
- [x] `FadeAnimator`
- [x] `FirstTimeUseCounter`
- [x] `FullscreenContentPage`
- [x] `GridItem`
- [x] `HighlightBar`
- [x] `HighlightImage`
- [x] `Icon`
- [x] `IconButton`
- [x] `IconComboBox`
- [x] `IconMenuItem`
- [x] `IconTextSwitch`
- [x] `InfoLabel`
- [x] `InteractionHintLabel`
- [x] `Label`
- [x] `LinkedLabel`
- [x] `ListItem`
- [x] `MenuItem`
- [x] `MenuLabel`
- [x] `MiniComboBox`
- [x] `OpacityRampEffect`
- [x] `OpacityRampEffectBase`
- [x] `Page`
- [x] `PageHeader`
- [x] `PanelBackground`
- [x] `PasswordField`
- [x] `ProgressBar`
- [x] `ProgressCircle`
- [x] `PullDownMenu`
- [x] `PushUpMenu`
- [x] `Remorse`
- [x] `RemorseItem`
- [x] `RemorsePopup`
- [x] `RemoveAnimation`
- [x] `SearchField`
- [x] `SecondaryButton`
- [x] `SectionHeader`
- [x] `Separator`
- [x] `SilicaFlickable`
- [x] `SilicaGridView`
- [x] `SilicaListView`
- [x] `Slider`
- [x] `SlideshowView`
- [x] `Switch`
- [x] `TapInteractionHint`
- [x] `TextArea`
- [x] `TextEditorLabel`
- [x] `TextField`
- [x] `TextSwitch`
- [x] `TimePicker`
- [x] `TimePickerDialog`
- [x] `TouchInteractionHint`
- [x] `ValueButton`
- [x] `VerticalScrollDecorator`
- [x] `ViewPlaceholder`

### Missing in Kremnium
- [ ] `ColorPicker`
- [ ] `ColorPickerDialog`
- [ ] `ColumnView`
- [ ] `HorizontalScrollDecorator`
- [ ] `Keypad`
- [ ] `NestedGridView`
- [ ] `PageBusyIndicator`
- [ ] `PageStack`
- [ ] `ProgressCircleBase`
- [ ] `PulleyAnimationHint`
- [ ] `ScrollDecorator`

### Extra in Kremnium (not in the device qmldir)
- `Clipboard`, `CoverAction`, `CoverActionList`, `DateTime`, `Formatter`, `GlassItem`, `Notices`, `PagedView`,
  `SilicaItem`: C++ types on the device, QML files in Kremnium.
- `DefaultCover`: private on the device, public in Kremnium.
- `HapticsEffect`, `HoldInteractionHint`, `SectionDivider`: not in the device snapshot.
- C++: `KremniumWindow` (window backend of `ApplicationWindow`), `RegExpValidator`.
- `Sailfish.Silica.private`: only `TabItem`, `TabBar`, `TabView`.

## Public C++ types (`Sailfish.Silica/*` in plugins.qmltypes)
Present = members and enum values found / all. Missing = the first public (non-`_`) ones.

| Type | Present | Missing |
|---|---|---|
| `BounceEffect` | 0/7 | active, difference, flickable, data, handlePress, handleMove, handleRelease |
| `BusyIndicatorSize` | 4/4 | - |
| `ButtonLayout` | 1/3 | rowSpacing, columnSpacing |
| `Clipboard` | 2/2 | - |
| `Cover` | 4/14 | status, allowResize, size, transparent, coverActionArea, requestResize, applicationWindowChanged, tryResize |
| `CoverAction` | 2/2 | - |
| `CoverActionList` | 2/6 | actions, iconBackground, window, trigger |
| `CutoutMode` | 0/2 | FullScreen, AvoidLandscapeCutout |
| `DateTime` | 3/3 | - |
| `DialogResult` | 0/3 | None, Accepted, Rejected |
| `DialogStatus` | 0/4 | Closed, Opening, Opened, Closing |
| `DimmedRegion` | 0/5 | color, area, target, exclude, updateRegion |
| `Dock` | 4/4 | - |
| `EnterKey` | 5/5 | - |
| `FocusBehavior` | 3/3 | - |
| `FormattingProxyModel` | 0/2 | sourceModel, formattedProperties |
| `GlassItem` | 7/14 | backgroundColor, pattern, defaultFalloffRadius, dashed, dashOffset, dashLength, dashMargin |
| `HorizontalAutoScroll` | 0/2 | leftMargin, rightMargin |
| `InverseMouseArea` | 0/5 | enabled, stealPress, pressedOutside, clickedOutside, cancelTouch |
| `Notice` | 18/18 | - |
| `Notices` | 1/4 | currentNoticeChanged |
| `OpacityRamp` | 6/6 | - |
| `Orientation` | 14/16 | the `None` value of two enums |
| `PageNavigation` | 0/11 | NoNavigation, Back, Forward, None, NoDirection, Up, Down, Left |
| `PageStackAction` | 5/5 | - |
| `PageStackBase` | 4/29 | pressed, backNavigation, forwardNavigation, horizontalNavigationStyle, navigationStyle, backFlickDifferenceChanged, forwardFlickDifferenceChanged, upFlickDifferenceChanged |
| `PageStatus` | 4/4 | - |
| `PagedView` | 4/39 | direction, horizontalAlignment, verticalAlignment, wrapMode, horizontalSpacing, verticalSpacing, contentItem, currentItem |
| `Palette` | 10/14 | wallpaperOverlayColorChanged, coverOverlayColorChanged |
| `Remorse` | 3/6 | private members only |
| `RoundedCorner` | 0/4 | x, y, radius, positionChanged |
| `Screen` | 7/15 | widthRatio, hasCutouts, topCutout, topLeftCorner, topRightCorner, bottomLeftCorner, bottomRightCorner, cutoutsChanged |
| `SilicaControl` | 0/0 | the type itself |
| `SilicaItem` | 2/2 | - |
| `StandardPaths` | 10/12 | qmlImportPath, resolveImport |
| `TabViewAction` | 0/2 | Animated, Immediate |
| `TextEditor` | 3/3 | - |
| `Theme` | 79/97 | buttonWidthTiny, patternImageChanged, backgroundMaterialChanged, wallpaperFilterChanged, coverOverlayColorChanged, setColorScheme, presenceColor, iconForMimeType |
| `TouchBlocker` | 0/1 | target |
| `TouchInteraction` | 7/7 | - |
| `TruncationMode` | 3/3 | - |
| `VerticalAutoScroll` | 0/2 | topMargin, bottomMargin |

## Other modules
- [x] `Sailfish.Pickers` (`pickers/`): Image, Music, Video, File and Content picker pages, Multi Image, Video and
  File picker dialogs. The file chooser of the xdg desktop portal picks; without a portal a plain folder list.
- [~] `Sailfish.WebView` (`webview/`): `WebView` and `WebViewPage` over QtWebEngine; Gecko-only API (frame scripts,
  messages) missing; `WebViewFlickable`, `SilicaWebView` missing.
- Not provided: `org.nemomobile.notifications` and `org.nemomobile.configuration`. They are not part of Silica, so
  they do not belong in kremnium; apps import
  `Nemo.Notifications` and `Nemo.Configuration`, the names in the Sailfish OS documentation.
- [ ] `Sailfish.Share` (`ShareAction`).

## What needs to be done
Missing types and members used by ported apps come first.
- [ ] `PageBusyIndicator` (sailhub, sailtrix).
- [ ] `DialogResult` and `DialogStatus` enums (used by ported apps for `Dialog.result` and `Dialog.status`).
- [ ] `PageNavigation` enum and `PageStack` navigation API: `backNavigation`, `forwardNavigation`,
  `navigationStyle`, `pressed`.
- [ ] `HorizontalScrollDecorator`, `ScrollDecorator` (sailtrix); `SilicaControl` (tooter Opal.Tabs).
- [ ] `PageStack` as a type, `ColumnView`, `NestedGridView`, `Keypad`, `ColorPicker`, `ColorPickerDialog`,
  `ProgressCircleBase`, `PulleyAnimationHint`.
- [ ] A horizontal `SilicaListView` cannot scroll (inner view fully expanded, contentWidth = width).
- [ ] Portrait rotation on a landscape screen.
- [ ] `Theme`: item sizes vs fonts (Nemo `itemSizeSmall` 40 for 20 + 14 px fonts, Silica 80 for 32 + 24): needs a
  decision; icon sizes follow item sizes since 6.1.1. Missing: `presenceColor()`, `PresenceMode`, `iconForMimeType()`,
  `setColorScheme()`, `buttonWidthTiny`, `dp()`.
- [ ] Inside `Page.qml` `Theme` is Nemo's (`import Nemo`), so `backGestureThreshold` is always the 64 px fallback.
- [ ] Cover: `Cover.status`, `size`, `transparent`, `CoverActionList.iconBackground`, `trigger()`.
- [ ] `Screen` cutouts and rounded corners; `CutoutMode`, `RoundedCorner`.
- [ ] `PagedView`: only `model`, `delegate`, `currentIndex` and `interactive` of 39.
- [ ] `InverseMouseArea`, `TouchBlocker`, `DimmedRegion`, `BounceEffect`, `HorizontalAutoScroll`,
  `VerticalAutoScroll`, `FormattingProxyModel`, `TabViewAction`.
- [ ] `ButtonLayout` `rowSpacing`, `columnSpacing`; `StandardPaths.qmlImportPath`, `resolveImport()`.
- [ ] `Sailfish.Share`, Gecko `Sailfish.WebView` API.
- [ ] API parity of the QML types that load: needs the device QML sources (not in `docs/device-silica/`).

## Notes
- Re-run the check against `docs/device-silica/plugins.qmltypes` when implementing C++/attached APIs.
