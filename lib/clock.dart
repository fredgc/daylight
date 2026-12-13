// Copyright 2024 Google LLC
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'cities.dart';
import 'l10n/l10n_extension.dart';
import 'location.dart';
import 'platform_info.dart';
import 'theme_controller.dart';
import 'time.dart';

class LocalClock extends StatefulWidget {
  const LocalClock({super.key});

  @override
  State<LocalClock> createState() => _LocalClockState();
}

class _LocalClockState extends State<LocalClock> {
  bool auto_update = true;
  LocalTime time = LocalTime();
  LocalLocation location = LocalLocation();

  String sub_text = "initial";
  Timer? short_timer;

  final TextEditingController debug_location = TextEditingController();
  final TextEditingController debug_time = TextEditingController();
  final TextEditingController debug_inc = TextEditingController();
  String error_string = "";
  String _appVersion = "";

  bool get is24HourMode {
    final current = LocaleController.currentLocale.value;
    final effective =
        (current != null && current != LocaleController.autoLocale)
            ? current
            : Localizations.localeOf(context);
    final isUSEnglish = effective.languageCode == 'en' &&
        (effective.countryCode == null ||
            effective.countryCode!.isEmpty ||
            effective.countryCode == 'US');
    return !isUSEnglish;
  }

  @override
  void initState() {
    super.initState();
    location.init(onUpdated: () {
      if (mounted) {
        updateTime();
      }
    });
    _loadAppVersion();
    LocaleController.currentLocale.addListener(_onLocaleChanged);

    short_timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      updateTime();
    });
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final ver = info.buildNumber.isNotEmpty
          ? '${info.version}+${info.buildNumber}'
          : info.version;
      if (mounted && ver.isNotEmpty) {
        setState(() {
          _appVersion = ver;
        });
      }
    } catch (_) {}
  }

  String _aboutLabel(BuildContext context) {
    final base = context.l10n.aboutTitle;
    return _appVersion.isNotEmpty ? '$base v$_appVersion' : base;
  }

  void _onLocaleChanged() {
    if (mounted) {
      updateTime();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    updateTime();
  }

  @override
  void dispose() {
    LocaleController.currentLocale.removeListener(_onLocaleChanged);
    super.dispose();
    short_timer?.cancel();
    debug_location.dispose();
    debug_time.dispose();
    debug_inc.dispose();
    location.dispose();
  }

  void updateTime() {
    if (auto_update) {
      time.update(DateTime.now(), location);
    } else {
      int increment = int.tryParse(debug_inc.text) ?? 0;
      if (increment > 0) {
        // For debugging.
        time.increment(increment, location);
      }
    }
    final is24Hour = mounted ? is24HourMode : true;
    String timeS = time.format(is24Hour: is24Hour);
    String locS = _formatLocationReadout(context);
    setState(() {
      sub_text = ("$timeS\n$locS");
    });
  }

  void startDebug() {
    setState(() {
      auto_update = false;
      debug_time.text = time.debugString();
      debug_location.text = location.toString();
      debug_inc.text = "0";
    });
  }

  void endDebug() {
    setState(() {
      auto_update = true;
    });
    if (location.isManual) {
      location.loadSaved().then((_) {
        if (mounted) {
          updateTime();
        }
      });
    } else {
      location.refresh(onUpdated: () {
        if (mounted) {
          updateTime();
        }
      });
    }
  }

  void toggleDebug() {
    if (auto_update) {
      startDebug();
    } else {
      endDebug();
    }
  }

  void transport() {
    print("Transport!");
    try {
      error_string = "";
      location.transport(debug_location.text);
      time.transport(debug_time.text, location);
    } catch (ex) {
      error_string = "$ex";
    }
    updateTime();
  }

  String _formatLocationReadout(BuildContext context) {
    if (!location.valid) {
      return mounted ? context.l10n.unknownLocation : location.toString();
    }
    if (location.label != null && location.label!.isNotEmpty) {
      return location.label!;
    }
    return "(${location.latitude.toStringAsFixed(2)}, ${location.longitude.toStringAsFixed(2)})";
  }

  void _showLocationPickerDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _LocationPickerDialog(
        isManual: location.isManual,
        currentLabel: location.label,
        currentLatitude: location.latitude,
        currentLongitude: location.longitude,
        onSelectAuto: () async {
          await location.setAutoLocation(onUpdated: () {
            if (mounted) {
              updateTime();
            }
          });
          if (mounted) {
            updateTime();
          }
        },
        onSelectManualCoordinates: () {
          _showManualCoordinatesDialog(context);
        },
        onSelectCity: (city) async {
          await location.setManualLocation(
            latitude: city.latitude,
            longitude: city.longitude,
            label: city.name,
          );
          if (mounted) {
            updateTime();
          }
        },
      ),
    );
  }

  void _showManualCoordinatesDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _ManualCoordinatesDialog(
        initialLatitude: location.valid ? location.latitude : null,
        initialLongitude: location.valid ? location.longitude : null,
        onSave: (lat, lon) async {
          await location.setManualLocation(latitude: lat, longitude: lon);
          if (mounted) {
            updateTime();
          }
        },
      ),
    );
  }

  void _showDocumentDialog(
      BuildContext context, String assetName, String title) {
    final documentFuture = loadLocalizedHtmlAsset(context, assetName);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _DocumentDialog(
        title: title,
        documentFuture: documentFuture,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (auto_update) {
      body = clock(context);
    } else {
      body = OrientationBuilder(
        builder: (context, orientation) {
          List<Widget> children = [
            clock(context),
            Expanded(child: debugControls(context)),
          ];
          if (orientation == Orientation.portrait) {
            return Column(children: children);
          } else {
            return Row(children: children);
          }
        },
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.appTitle),
        actions: [
          IconButton(
            icon: Icon(
              location.isManual
                  ? Icons.location_city_outlined
                  : Icons.location_on_outlined,
            ),
            tooltip: context.l10n.selectLocationTooltip,
            onPressed: () => _showLocationPickerDialog(context),
          ),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeController.currentThemeMode,
            builder: (context, themeMode, _) {
              final icon = switch (themeMode) {
                ThemeMode.dark => Icons.dark_mode_outlined,
                ThemeMode.light => Icons.light_mode_outlined,
                ThemeMode.system => Icons.brightness_auto_outlined,
              };
              return PopupMenuButton<ThemeMode>(
                icon: Icon(icon),
                tooltip: context.l10n.switchThemeTooltip,
                initialValue: themeMode,
                onSelected: ThemeController.setThemeMode,
                itemBuilder: (context) => [
                  CheckedPopupMenuItem<ThemeMode>(
                    value: ThemeMode.system,
                    checked: themeMode == ThemeMode.system,
                    child: Text(context.l10n.themeSystem),
                  ),
                  CheckedPopupMenuItem<ThemeMode>(
                    value: ThemeMode.light,
                    checked: themeMode == ThemeMode.light,
                    child: Text(context.l10n.themeLight),
                  ),
                  CheckedPopupMenuItem<ThemeMode>(
                    value: ThemeMode.dark,
                    checked: themeMode == ThemeMode.dark,
                    child: Text(context.l10n.themeDark),
                  ),
                ],
              );
            },
          ),
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language_rounded),
            tooltip: context.l10n.switchLanguageTooltip,
            initialValue: LocaleController.currentLocale.value ??
                LocaleController.autoLocale,
            onSelected: (loc) {
              LocaleController.setLocale(loc);
              updateTime();
            },
            itemBuilder: (context) => [
              CheckedPopupMenuItem<Locale>(
                value: LocaleController.autoLocale,
                checked: LocaleController.currentLocale.value == null,
                child: Text(context.l10n.languageAuto),
              ),
              for (final locale in LocaleController.supportedLocales)
                CheckedPopupMenuItem<Locale>(
                  value: locale,
                  checked: LocaleController.currentLocale.value?.languageCode ==
                      locale.languageCode,
                  child: Text(LocaleController.languageDisplayName(locale)),
                ),
            ],
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.info_outline),
            tooltip: context.l10n.aboutTitle,
            onSelected: (value) {
              if (value == 'about') {
                _showDocumentDialog(context, 'about', _aboutLabel(context));
              } else if (value == 'privacy') {
                _showDocumentDialog(
                    context, 'privacy', context.l10n.privacyPolicyTitle);
              } else if (value == 'terms') {
                _showDocumentDialog(
                    context, 'terms', context.l10n.termsOfServiceTitle);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'about',
                child: Text(_aboutLabel(context)),
              ),
              PopupMenuItem<String>(
                value: 'privacy',
                child: Text(context.l10n.privacyPolicyTitle),
              ),
              PopupMenuItem<String>(
                value: 'terms',
                child: Text(context.l10n.termsOfServiceTitle),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }

  Widget clock(BuildContext context) {
    final is24Hour = is24HourMode;

    return Semantics(
      label: context.l10n.clockFaceSemantics,
      child: GestureDetector(
        onDoubleTap: () {
          toggleDebug();
        },
        child: Align(
          alignment: Alignment.center,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: DaylightAnalogClock(
              hour: time.hour,
              minute: time.minute,
              second: time.second,
              secondsPerMinute: time.seconds_per_minute,
              is24Hour: is24Hour,
              child: clockReadout(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget clockReadout(BuildContext context) {
    final is24Hour = is24HourMode;
    final timeS = time.format(is24Hour: is24Hour);
    final locS = _formatLocationReadout(context);
    final displayText = "$timeS\n$locS";

    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: colorScheme.outline),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Align(
        alignment: const FractionalOffset(0.5, 0.75),
        child: Text(
          displayText,
          style: const TextStyle(fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget debugControls(BuildContext context) {
    return ListView(
      children: <Widget>[
        Text(
          error_string,
          style: TextStyle(
            fontSize: 10,
            color: Theme.of(context).colorScheme.error,
          ),
        ),
        TextField(
          controller: debug_location,
          onSubmitted: (value) {
            transport();
          },
          style: const TextStyle(fontSize: 10),
          decoration: InputDecoration(
            hintText: context.l10n.locationHint,
          ),
        ),
        TextField(
          controller: debug_time,
          onSubmitted: (value) {
            transport();
          },
          style: const TextStyle(fontSize: 10),
          decoration: InputDecoration(
            hintText: context.l10n.dateTimeHint,
          ),
        ),
        TextField(
          controller: debug_inc,
          style: const TextStyle(fontSize: 10),
          decoration: InputDecoration(
            hintText: context.l10n.incrementSpeedHint,
          ),
        ),
        IconButton(
          onPressed: transport,
          icon: const Icon(Icons.drive_file_move_outline),
          tooltip: context.l10n.transportTooltip,
          iconSize: 16,
        ),
      ],
    );
  }
}

/// Analog clock supporting both 12-hour (1-12) and 24-hour (0-23) dials
/// with a variable-speed second hand.
class DaylightAnalogClock extends StatelessWidget {
  final int hour;
  final int minute;
  final int second;
  final int secondsPerMinute;
  final bool is24Hour;
  final Widget? child;

  const DaylightAnalogClock({
    super.key,
    required this.hour,
    required this.minute,
    required this.second,
    required this.secondsPerMinute,
    required this.is24Hour,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dialColor = colorScheme.brightness == Brightness.dark
        ? colorScheme.surfaceContainer
        : colorScheme.surfaceContainerLowest;
    final foregroundColor = colorScheme.onSurface;

    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: ClockDialPainter(
          is24Hour: is24Hour,
          dialColor: dialColor,
          markingColor: foregroundColor,
          hourNumberColor: foregroundColor,
        ),
        foregroundPainter: ClockHandsPainter(
          hour: hour,
          minute: minute,
          second: second,
          secondsPerMinute: secondsPerMinute,
          is24Hour: is24Hour,
          handColor: foregroundColor,
        ),
        child: child,
      ),
    );
  }
}

/// Paints the analog clock dial, tick markings, and hour numbers.
class ClockDialPainter extends CustomPainter {
  final bool is24Hour;
  final Color dialColor;
  final Color markingColor;
  final Color hourNumberColor;

  const ClockDialPainter({
    required this.is24Hour,
    this.dialColor = Colors.white,
    this.markingColor = Colors.black,
    this.hourNumberColor = Colors.black,
  });

  static const List<String> hourNumbers12 = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
    '11',
    '12',
  ];

  static const List<String> hourNumbers24 = [
    '0',
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
    '11',
    '12',
    '13',
    '14',
    '15',
    '16',
    '17',
    '18',
    '19',
    '20',
    '21',
    '22',
    '23',
  ];

  static List<String> hourLabels(bool is24Hour) =>
      is24Hour ? hourNumbers24 : hourNumbers12;

  @override
  void paint(Canvas canvas, Size size) {
    final double clockRadius = min(size.width, size.height) / 2;
    canvas.translate(size.width / 2, size.height / 2);

    canvas.drawCircle(
      Offset.zero,
      clockRadius,
      Paint()
        ..isAntiAlias = true
        ..color = dialColor
        ..style = PaintingStyle.fill,
    );

    final double innerRadius = _drawMarkings(canvas, clockRadius);
    final double hourNumberRadius = innerRadius * 0.85;
    _drawHourNumbers(canvas, hourNumberRadius);
  }

  double _drawMarkings(Canvas canvas, double radius) {
    final double markingRadius = radius * 0.95;
    final double smallMarkingWidth = (radius - markingRadius) / 1.5;
    final double bigMarkingWidth = radius - markingRadius;

    final List<Offset> smallMarkings = [];
    final List<Offset> bigMarkings = [];

    if (is24Hour) {
      for (int i = 0; i < 24; i++) {
        final double angle = i * 2 * pi / 24;
        final Offset pt = Offset(
          sin(angle) * markingRadius,
          -cos(angle) * markingRadius,
        );
        if (i % 2 == 0) {
          bigMarkings.add(pt);
        } else {
          smallMarkings.add(pt);
        }
      }
    } else {
      for (int i = 0; i < 60; i++) {
        final double angle = i * 2 * pi / 60;
        final Offset pt = Offset(
          sin(angle) * markingRadius,
          -cos(angle) * markingRadius,
        );
        if (i % 5 == 0) {
          bigMarkings.add(pt);
        } else {
          smallMarkings.add(pt);
        }
      }
    }

    canvas.drawPoints(
      PointMode.points,
      smallMarkings,
      Paint()
        ..isAntiAlias = true
        ..color = markingColor
        ..strokeWidth = smallMarkingWidth
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPoints(
      PointMode.points,
      bigMarkings,
      Paint()
        ..isAntiAlias = true
        ..color = markingColor
        ..strokeWidth = bigMarkingWidth
        ..strokeCap = StrokeCap.round,
    );

    return markingRadius - bigMarkingWidth / 2;
  }

  void _drawHourNumbers(Canvas canvas, double radius) {
    final labels = hourLabels(is24Hour);
    final int count = labels.length;
    final double fontSize = is24Hour ? radius / 7.5 : radius / 4.0;

    for (int i = 0; i < count; i++) {
      // For 24-hour mode, index 0 ('0') is at top (angle 0).
      // For 12-hour mode, index 0 ('1') is at 1 o'clock and index 11 ('12') is at top.
      final int position = is24Hour ? i : (i + 1) % count;
      final double angle = position * 2 * pi / count;
      final textPainter = TextPainter(
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: labels[i],
          style: TextStyle(fontSize: fontSize, color: hourNumberColor),
        ),
      )..layout();

      final double x = sin(angle) * radius;
      final double y = -cos(angle) * radius;
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ClockDialPainter oldDelegate) {
    return oldDelegate.is24Hour != is24Hour ||
        oldDelegate.dialColor != dialColor ||
        oldDelegate.markingColor != markingColor ||
        oldDelegate.hourNumberColor != hourNumberColor;
  }
}

/// Paints the hour, minute, and variable-speed second hands and center point.
class ClockHandsPainter extends CustomPainter {
  final int hour;
  final int minute;
  final int second;
  final int secondsPerMinute;
  final bool is24Hour;
  final Color handColor;

  const ClockHandsPainter({
    required this.hour,
    required this.minute,
    required this.second,
    required this.secondsPerMinute,
    required this.is24Hour,
    this.handColor = Colors.black,
  });

  /// Returns the clockwise angle in radians from the top of the dial (0 = top).
  static double hourHandAngle(int hour, int minute, {required bool is24Hour}) {
    if (is24Hour) {
      return ((hour % 24) + minute / 60.0) * 2 * pi / 24;
    }
    return ((hour % 12) + minute / 60.0) * 2 * pi / 12;
  }

  static double minuteHandAngle(int minute) {
    return (minute % 60) * 2 * pi / 60;
  }

  static double secondHandAngle(int second, int secondsPerMinute) {
    if (secondsPerMinute <= 0) return 0.0;
    return second * 2 * pi / secondsPerMinute;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double clockRadius = min(size.width, size.height) / 2;
    final double markingRadius = clockRadius * 0.95;
    final double bigMarkingWidth = clockRadius - markingRadius;
    final double hourNumberRadius =
        (markingRadius - bigMarkingWidth / 2) * 0.85;

    canvas.translate(size.width / 2, size.height / 2);

    final double hourLength = hourNumberRadius * 0.75;
    final double hourWidth = hourLength * 0.09;
    final double minuteLength = hourNumberRadius;
    final double minuteWidth = hourNumberRadius * 0.03;
    final double secondLength = clockRadius * 0.85;
    const double secondWidth = 1.5;

    _drawHand(
      canvas,
      hourHandAngle(hour, minute, is24Hour: is24Hour),
      hourLength,
      hourWidth,
    );
    _drawHand(
      canvas,
      minuteHandAngle(minute),
      minuteLength,
      minuteWidth,
    );
    _drawHand(
      canvas,
      secondHandAngle(second, secondsPerMinute),
      secondLength,
      secondWidth,
    );

    canvas.drawPoints(
      PointMode.points,
      [Offset.zero],
      Paint()
        ..isAntiAlias = true
        ..color = handColor
        ..strokeWidth = hourWidth * 2.0
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawHand(Canvas canvas, double angle, double length, double width) {
    final Offset tip = Offset(sin(angle) * length, -cos(angle) * length);
    canvas.drawLine(
      Offset.zero,
      tip,
      Paint()
        ..isAntiAlias = true
        ..color = handColor
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant ClockHandsPainter oldDelegate) {
    return oldDelegate.hour != hour ||
        oldDelegate.minute != minute ||
        oldDelegate.second != second ||
        oldDelegate.secondsPerMinute != secondsPerMinute ||
        oldDelegate.is24Hour != is24Hour ||
        oldDelegate.handColor != handColor;
  }
}

class DocumentContent extends StatefulWidget {
  final String html;
  final bool? plainTextLinks;

  const DocumentContent({
    super.key,
    required this.html,
    this.plainTextLinks,
  });

  @override
  State<DocumentContent> createState() => _DocumentContentState();
}

class _DocumentContentState extends State<DocumentContent> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  Future<void> _launch(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final segments = parseDocumentSegments(widget.html);
    final theme = Theme.of(context);
    final linkColor = theme.colorScheme.primary;

    final usePlainTextLinks = widget.plainTextLinks ?? PlatformInfo.isAndroidTv;
    final spans = <InlineSpan>[];
    for (final segment in segments) {
      if (segment.isLink) {
        if (usePlainTextLinks) {
          final url = segment.url!;
          final stripped = url.replaceFirst(RegExp(r'^https?://'), '');
          final plain =
              stripped.toLowerCase() == segment.text.trim().toLowerCase()
                  ? url
                  : '${segment.text} ($url)';
          spans.add(TextSpan(text: plain));
        } else {
          final recognizer = TapGestureRecognizer()
            ..onTap = () => _launch(segment.url!);
          _recognizers.add(recognizer);
          spans.add(
            TextSpan(
              text: segment.text,
              style: TextStyle(
                color: linkColor,
                decoration: TextDecoration.underline,
              ),
              mouseCursor: SystemMouseCursors.click,
              recognizer: recognizer,
            ),
          );
        }
      } else {
        spans.add(TextSpan(text: segment.text));
      }
    }

    return SelectionArea(
      child: Text.rich(
        TextSpan(
          style: theme.textTheme.bodyMedium,
          children: spans,
        ),
      ),
    );
  }
}

class _DocumentDialog extends StatefulWidget {
  final String title;
  final Future<String> documentFuture;

  const _DocumentDialog({
    required this.title,
    required this.documentFuture,
  });

  @override
  State<_DocumentDialog> createState() => _DocumentDialogState();
}

class _DocumentDialogState extends State<_DocumentDialog> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollBy(double delta) {
    if (!_scrollController.hasClients) return;
    final target = (_scrollController.offset + delta).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _scrollBy(120),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _scrollBy(-120),
        const SingleActivator(LogicalKeyboardKey.pageDown): () =>
            _scrollBy(320),
        const SingleActivator(LogicalKeyboardKey.pageUp): () => _scrollBy(-320),
      },
      child: AlertDialog(
        title: Text(widget.title),
        content: SizedBox(
          width: min(MediaQuery.sizeOf(context).width * 0.85, 560),
          child: FutureBuilder<String>(
            future: widget.documentFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final text = snapshot.data ?? '';
              return ExcludeFocus(
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: DocumentContent(html: text),
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.closeButtonLabel),
          ),
        ],
      ),
    );
  }
}

class _LocationPickerDialog extends StatefulWidget {
  final bool isManual;
  final String? currentLabel;
  final double currentLatitude;
  final double currentLongitude;
  final Future<void> Function() onSelectAuto;
  final VoidCallback onSelectManualCoordinates;
  final Future<void> Function(PresetCity city) onSelectCity;

  const _LocationPickerDialog({
    required this.isManual,
    required this.currentLabel,
    required this.currentLatitude,
    required this.currentLongitude,
    required this.onSelectAuto,
    required this.onSelectManualCoordinates,
    required this.onSelectCity,
  });

  @override
  State<_LocationPickerDialog> createState() => _LocationPickerDialogState();
}

class _LocationPickerDialogState extends State<_LocationPickerDialog> {
  final ScrollController _scrollController = ScrollController();
  String _query = '';

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lowerQuery = _query.trim().toLowerCase();
    final filteredCities = lowerQuery.isEmpty
        ? presetCities
        : presetCities
            .where(
              (c) =>
                  c.name.toLowerCase().contains(lowerQuery) ||
                  c.country.toLowerCase().contains(lowerQuery),
            )
            .toList();
    final dialogSize = MediaQuery.sizeOf(context);
    final isCustomCoords = widget.isManual && widget.currentLabel == null;

    return AlertDialog(
      title: Text(context.l10n.selectLocationTitle),
      content: SizedBox(
        width: min(dialogSize.width * 0.85, 520),
        height: min(dialogSize.height * 0.65, 460),
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Builder(
                            builder: (itemContext) => ListTile(
                              autofocus: true,
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                              ),
                              leading: const Icon(Icons.my_location),
                              title: Text(context.l10n.locationAutoGps),
                              trailing: !widget.isManual
                                  ? const Icon(Icons.check)
                                  : null,
                              onFocusChange: (hasFocus) {
                                if (hasFocus) {
                                  Scrollable.ensureVisible(
                                    itemContext,
                                    alignment: 0.2,
                                    duration: const Duration(milliseconds: 100),
                                  );
                                }
                              },
                              onTap: () async {
                                Navigator.of(context).pop();
                                await widget.onSelectAuto();
                              },
                            ),
                          ),
                          Builder(
                            builder: (itemContext) => ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                              ),
                              leading:
                                  const Icon(Icons.edit_location_alt_outlined),
                              title:
                                  Text(context.l10n.locationManualCoordinates),
                              subtitle: isCustomCoords
                                  ? Text(
                                      '${widget.currentLatitude.toStringAsFixed(2)}, '
                                      '${widget.currentLongitude.toStringAsFixed(2)}',
                                    )
                                  : null,
                              trailing: isCustomCoords
                                  ? const Icon(Icons.check)
                                  : null,
                              onFocusChange: (hasFocus) {
                                if (hasFocus) {
                                  Scrollable.ensureVisible(
                                    itemContext,
                                    alignment: 0.2,
                                    duration: const Duration(milliseconds: 100),
                                  );
                                }
                              },
                              onTap: () {
                                Navigator.of(context).pop();
                                widget.onSelectManualCoordinates();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: context.l10n.locationFilterHint,
                          isDense: true,
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _query = value;
                          });
                          if (_scrollController.hasClients) {
                            _scrollController.jumpTo(0);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const Divider(height: 1),
                for (final city in filteredCities)
                  Builder(
                    builder: (itemContext) {
                      final isSelected =
                          widget.isManual && widget.currentLabel == city.name;
                      return ListTile(
                        title: Text(city.displayName),
                        subtitle: Text(
                          '${city.latitude.toStringAsFixed(2)}, '
                          '${city.longitude.toStringAsFixed(2)}',
                        ),
                        trailing: isSelected ? const Icon(Icons.check) : null,
                        onFocusChange: (hasFocus) {
                          if (hasFocus) {
                            Scrollable.ensureVisible(
                              itemContext,
                              alignment: 0.5,
                              duration: const Duration(milliseconds: 100),
                            );
                          }
                        },
                        onTap: () async {
                          await widget.onSelectCity(city);
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.closeButtonLabel),
        ),
      ],
    );
  }
}

class _ManualCoordinatesDialog extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final Future<void> Function(double latitude, double longitude) onSave;

  const _ManualCoordinatesDialog({
    required this.initialLatitude,
    required this.initialLongitude,
    required this.onSave,
  });

  @override
  State<_ManualCoordinatesDialog> createState() =>
      _ManualCoordinatesDialogState();
}

class _ManualCoordinatesDialogState extends State<_ManualCoordinatesDialog> {
  late final TextEditingController _latController;
  late final TextEditingController _lonController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _latController = TextEditingController(
      text: widget.initialLatitude?.toStringAsFixed(4) ?? '',
    );
    _lonController = TextEditingController(
      text: widget.initialLongitude?.toStringAsFixed(4) ?? '',
    );
  }

  @override
  void dispose() {
    _latController.dispose();
    _lonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final lat = double.tryParse(_latController.text.trim());
    final lon = double.tryParse(_lonController.text.trim());
    if (lat == null ||
        lon == null ||
        lat < -90 ||
        lat > 90 ||
        lon < -180 ||
        lon > 180) {
      setState(() {
        _errorText = context.l10n.invalidCoordinatesError;
      });
      return;
    }
    await widget.onSave(lat, lon);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.locationManualCoordinates),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _latController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                signed: true,
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: context.l10n.latitudeLabel,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _lonController,
              keyboardType: const TextInputType.numberWithOptions(
                signed: true,
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: context.l10n.longitudeLabel,
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorText!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancelButtonLabel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(context.l10n.saveButtonLabel),
        ),
      ],
    );
  }
}
