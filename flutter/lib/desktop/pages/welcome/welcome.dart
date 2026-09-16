import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:openuu/common.dart';
import '../../widgets/ui_tokens.dart';

part 'devices_painter.dart';

/// OpenUU's signed-out landing page. Authentication and navigation stay in the
/// existing desktop shell; this widget only owns the presentation.
class DesktopWelcomePage extends StatelessWidget {
  final VoidCallback onLogin;
  final VoidCallback onAssistance;
  final VoidCallback onFavorites;
  final VoidCallback? onSettings;
  final VoidCallback? onDevices;
  final Widget? content;
  final bool settingsSelected;
  final bool assistanceSelected;
  final bool favoritesSelected;
  final Widget? header;
  final Widget? deviceItem;
  const DesktopWelcomePage(
      {super.key,
      required this.onLogin,
      required this.onAssistance,
      required this.onFavorites,
      this.onSettings,
      this.onDevices,
      this.content,
      this.header,
      this.deviceItem,
      this.assistanceSelected = false,
      this.favoritesSelected = false,
      this.settingsSelected = false});

  /// The light primary, kept as a constant because callers use it in
  /// const expressions; a themed caller reads UiColor.of(context).primary.
  static const blue = UiColor.primary;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: UiColor.of(context).panelBg,
      child: Column(children: [
        Expanded(child: LayoutBuilder(builder: (context, constraints) {
          return Row(children: [
            SizedBox(
                width: UiSpace.sidebarWidth,
                child: Column(children: [
                  const SizedBox(height: UiSpace.sidebarPaddingTop),
                  _group(context, translate('My devices'), Icons.devices_outlined),
                  if (deviceItem != null) deviceItem!,
                  _item(context, 
                      translate('All devices'),
                      Icons.grid_view_rounded,
                      !settingsSelected &&
                          !assistanceSelected &&
                          !favoritesSelected &&
                          deviceItem == null,
                      onDevices ?? () {}),
                  _item(context, translate('Favorite devices'), Icons.bookmark,
                      favoritesSelected, onFavorites),
                  const SizedBox(height: UiSpace.sidebarGroupGap),
                  _group(context, translate('Remote assistance'), Icons.crop_free),
                  _item(context, translate('Start assistance'), Icons.screen_share,
                      assistanceSelected, onAssistance),
                  const Spacer(),
                  Divider(height: 1, color: UiColor.of(context).border),
                  const SizedBox(height: UiSpace.sidebarFooterDividerGap),
                  if (onSettings != null)
                    _item(context, translate('Settings'), Icons.settings_outlined,
                        settingsSelected, onSettings!),
                  const SizedBox(height: UiSpace.s3),
                ])),
            Expanded(
                child: Container(
                    decoration: BoxDecoration(
                        color: UiColor.of(context).surface,
                        border: Border.all(color: UiColor.of(context).border),
                        borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(14))),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                              padding: const EdgeInsets.fromLTRB(
                                  UiSpace.pagePaddingX,
                                  UiSpace.pagePaddingTop,
                                  UiSpace.pagePaddingX,
                                  UiSpace.pageTitleMarginBottom),
                              child: header ??
                                  Text(
                                      settingsSelected
                                          ? translate('Settings')
                                          : favoritesSelected
                                              ? translate('Favorite devices')
                                              : translate('All devices'),
                                      style: UiType.of(context).pageTitle)),
                          Expanded(child: content ?? _welcomeContent()),
                        ]))),
          ]);
        })),
      ]),
    );
  }

  Widget _welcomeContent() => LayoutBuilder(builder: (context, bounds) {
        final inset = UiSpace.pagePaddingX;
        final gap = (bounds.maxHeight * .035).clamp(10.0, 28.0);
        final contentWidth = math.max(0.0, bounds.maxWidth - inset * 2);
        // Reserve room for a two-line caption, the button and all vertical gaps.
        // Both axes constrain the artwork, including short ultrawide windows.
        final imageHeight = math.min(
          math.min(contentWidth * .78, 640.0) / 1.6,
          math.max(64.0, bounds.maxHeight - 180.0 - gap * 2),
        );
        final textStyle = UiType.of(context).rowTitle.copyWith(
            fontWeight: FontWeight.w400, height: 1.6, fontSize: 15);
        return Center(
            child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: inset, vertical: 16),
          child: SizedBox(
              width: contentWidth,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(
                    key: const ValueKey('welcome-artwork'),
                    width: imageHeight * 1.6,
                    height: imageHeight,
                    child: const CustomPaint(painter: _DevicesPainter())),
                SizedBox(height: gap),
                Text(
                    translate(
                        'Access your devices for work, games and file transfers.'),
                    textAlign: TextAlign.center,
                    style: textStyle),
                SizedBox(height: gap),
                FilledButton(
                    key: const ValueKey('welcome-login'),
                    onPressed: onLogin,
                    style: FilledButton.styleFrom(
                        backgroundColor: UiColor.of(context).primaryFill,
                        foregroundColor: UiColor.of(context).onPrimary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 26, vertical: 11),
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(UiSpace.buttonRadius))),
                    child: Text(translate('Sign in'),
                        style: textStyle.copyWith(
                            color: UiColor.of(context).onPrimary))),
                SizedBox(height: gap),
              ])),
        ));
      });

  Widget _group(BuildContext context, String title, IconData icon) => SizedBox(
      height: UiSpace.sidebarGroupLabelHeight,
      child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: UiSpace.sidebarPaddingX + UiSpace.sidebarIndentL1),
          child: Row(children: [
            Icon(icon, size: UiSpace.sidebarIconSize, color: UiColor.of(context).muted),
            const SizedBox(width: UiSpace.sidebarIconGap),
            Expanded(child: Text(title, style: UiType.of(context).sidebarGroup)),
            Icon(Icons.keyboard_arrow_up,
                size: 16, color: UiColor.of(context).faint)
          ])));

  Widget _item(BuildContext context, String title, IconData icon, bool selected,
          VoidCallback onTap) =>
      navItem(context, title, icon, selected, onTap);

  /// One row of the rail. Public because the device page contributes a row of
  /// its own and there is only one shape for a selected item: the tint, the
  /// blue bar, the height. A second implementation of it is what made the
  /// selected device look pasted on.
  static Widget navItem(
      BuildContext context,
          String title, IconData icon, bool selected, VoidCallback onTap) =>
      Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: UiSpace.sidebarPaddingX,
              vertical: UiSpace.sidebarItemGap / 2),
          child: Material(
              color: selected
                  ? UiColor.of(context).primaryTint
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(UiSpace.sidebarRadius),
              child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(UiSpace.sidebarRadius),
                  child: SizedBox(
                      height: UiSpace.sidebarItemHeight,
                      child: Row(children: [
                        Container(
                            width: 3,
                            height: 16,
                            decoration: BoxDecoration(
                                color:
                                    selected ? blue : Colors.transparent,
                                borderRadius: BorderRadius.circular(3))),
                        const SizedBox(width: UiSpace.sidebarIndentL2 - 3),
                        Icon(icon, color: blue, size: UiSpace.sidebarIconSize),
                        const SizedBox(width: UiSpace.sidebarIconGap),
                        Expanded(
                            child: Text(title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: selected
                                    ? UiType.of(context).sidebarItemSelected
                                    : UiType.of(context).sidebarItem)),
                        const SizedBox(width: UiSpace.s2),
                      ])))));
}
