import 'package:flutter/material.dart';
import '../../common.dart';
import '../../models/online_poller.dart';
import '../../models/online_presence.dart';
import 'welcome.dart';
import '../widgets/preview.dart';
import '../widgets/ui_tokens.dart';
import '../widgets/quick_launch.dart';
import '../widgets/device_action_bar.dart';

/// Device details use the existing peer connection actions supplied by the caller.
class DesktopDevicePage extends StatefulWidget {
  final void Function(String)? onQuickLaunch;
  final String name;
  final String id;
  final VoidCallback onBack, onLogin, onSettings, onAssistance, onFavorites;
  final VoidCallback onConnect, onWatch, onFiles, onTerminal, onTunnel;

  /// Supplied by a widget test, which has no bridge to the Rust side.
  @visibleForTesting
  final OnlinePoller? poller;

  /// Likewise: the translation table lives behind the same bridge.
  @visibleForTesting
  final String Function(String)? translator;

  const DesktopDevicePage({super.key, this.onQuickLaunch, required this.name, required this.id,
    this.poller, this.translator,
    required this.onBack, required this.onLogin,
    required this.onSettings, required this.onAssistance, required this.onFavorites,
    required this.onConnect, required this.onWatch, required this.onFiles, required this.onTerminal,
    required this.onTunnel});

  @override
  State<DesktopDevicePage> createState() => _DesktopDevicePageState();
}

class _DesktopDevicePageState extends State<DesktopDevicePage> {
  late final OnlinePoller _poller;

  @override
  void initState() {
    super.initState();
    // Nobody else asks the server about this device: the batch query lives in
    // the legacy peers view, which this page does not mount.
    _poller = widget.poller ??
        OnlinePoller(
            name: 'DesktopDevicePage',
            onChanged: () {
              if (mounted) setState(() {});
            });
    _poller
      ..start()
      ..watch([widget.id]);
  }

  @override
  void didUpdateWidget(DesktopDevicePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) {
      _poller.watch([widget.id]);
    }
  }

  @override
  void dispose() {
    _poller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = UiColor.of(context);
    final type = UiType.of(context);
    final name = widget.name;
    final id = widget.id;
    final onQuickLaunch = widget.onQuickLaunch;
    final presence = _poller.presenceOf(id);
    final online = presence == PeerPresence.online;
    // Three states, three sentences: "not asked yet" is not "offline".
    final tr = widget.translator ?? translate;
    final status = tr(switch (presence) {
      PeerPresence.online => 'Online',
      PeerPresence.offline => 'Offline',
      PeerPresence.unknown => 'Status unknown',
    });
    return DesktopWelcomePage(
      onLogin: widget.onLogin, onSettings: widget.onSettings, onDevices: widget.onBack,
      onAssistance: widget.onAssistance, onFavorites: widget.onFavorites,
      // The same row the rail draws for everything else. It used to be a
      // ListTile in a hard-coded box with the status on a second line, which
      // made the selected device taller and a different colour from the
      // selected item above it. The status is in the header to the right.
      deviceItem: DesktopWelcomePage.navItem(
          context, name, Icons.desktop_windows_outlined, true, () {}),
      header: Row(children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: ui.inverseSurface, borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.circle, size: 8, color: online ? ui.ready : ui.muted),
            const SizedBox(width: 5), Text(status, style: TextStyle(color: ui.onInverseSurface, fontSize: 12))])),
        const SizedBox(width: 12),
        Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600))),
        Tooltip(message: 'ID: $id', child: const Icon(Icons.info_outline, size: 20)),
      ]),
      content: LayoutBuilder(builder: (context, bounds) {
        final inset = (bounds.maxWidth * .05).clamp(20.0, 48.0);
        return SingleChildScrollView(padding: EdgeInsets.fromLTRB(inset, 20, inset, 28),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: ui.surface, border: Border.all(color: ui.border), borderRadius: BorderRadius.circular(6)),
              child: Column(children: [
                DesktopPreviewPanel(peer: id, onConnect: widget.onConnect),
                DeviceActionBar(id: id, onFiles: widget.onFiles, onWatch: widget.onWatch,
                  onTerminal: widget.onTerminal, onTunnel: widget.onTunnel),
              ])),
            // The heading sits outside the card: the card itself is either a
            // dashed placeholder or a grid of shortcuts, and neither wants a
            // title bar of its own.
            if (onQuickLaunch != null) ...[
              const SizedBox(height: 22),
              Text(translate('Quick launch'), style: type.groupTitle),
              const SizedBox(height: UiSpace.s3),
              QuickLaunchPanel(peer: id, onOpen: onQuickLaunch),
            ],
          ]));
      }),
    );
  }

}
