import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/design_system/app_theme.dart';
import 'package:itqan/features/profile/presentation/screens/image_crop_screen.dart';
import 'package:itqan/l10n/app_localizations.dart';

/// Valid 1x1 PNG image bytes for testing without depending on external decoders.
final Uint8List testImageBytes = Uint8List.fromList([
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

Widget buildTestWidget({
  required Uint8List imageBytes,
  CropController? controller,
}) {
  return MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: AppTheme.lightTheme,
    home: ImageCropScreen(imageBytes: imageBytes, controller: controller),
  );
}

void main() {
  group('ImageCropScreen Widget Tests', () {
    testWidgets(
      'renders crop screen with title, instructions, and action buttons',
      (tester) async {
        await tester.runAsync(() async {
          await tester.pumpWidget(buildTestWidget(imageBytes: testImageBytes));
          await Future.delayed(const Duration(milliseconds: 300));
        });
        await tester.pump();

        expect(find.text('قص الصورة الشخصية'), findsOneWidget);
        expect(
          find.text('اسحب وحدد الجزء المربع المطلوب إظهاره من الصورة'),
          findsOneWidget,
        );
        expect(find.text('تأكيد القص'), findsOneWidget);
        expect(find.text('إلغاء'), findsOneWidget);
        expect(find.byType(Crop), findsOneWidget);

        final cropWidget = tester.widget<Crop>(find.byType(Crop));
        expect(cropWidget.interactive, isFalse);
        expect(cropWidget.aspectRatio, 1.0);
        expect(cropWidget.initialRectBuilder, isNotNull);

        // Reset button in AppBar
        expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
      },
    );

    testWidgets('cancelling pops with null result', (tester) async {
      Uint8List? result = Uint8List(0);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  result = await Navigator.of(context).push<Uint8List>(
                    MaterialPageRoute(
                      builder: (_) =>
                          ImageCropScreen(imageBytes: testImageBytes),
                    ),
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
        ),
      );

      // Open screen
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.runAsync(() async {
        await Future.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();

      expect(find.text('قص الصورة الشخصية'), findsOneWidget);

      // Tap cancel button
      await tester.tap(find.text('إلغاء'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('قص الصورة الشخصية'), findsNothing);
      expect(result, isNull);
    });

    testWidgets(
      'confirming crop triggers crop on controller and handles success',
      (tester) async {
        final fakeController = CropController();
        Uint8List? returnedBytes;

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () async {
                    returnedBytes = await Navigator.of(context).push<Uint8List>(
                      MaterialPageRoute(
                        builder: (_) => ImageCropScreen(
                          imageBytes: testImageBytes,
                          controller: fakeController,
                        ),
                      ),
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        await tester.runAsync(() async {
          await Future.delayed(const Duration(milliseconds: 300));
        });
        await tester.pump();

        expect(find.text('قص الصورة الشخصية'), findsOneWidget);

        // Tap Confirm Crop
        await tester.tap(find.text('تأكيد القص'));
        await tester.pump();

        // Loading state is displayed
        expect(find.text('جاري معالجة الصورة...'), findsOneWidget);

        // Simulate delegate onCropped callback with CropSuccess
        final croppedMock = Uint8List.fromList([1, 2, 3, 4]);
        final cropFinder = find.byType(Crop);
        final cropWidget = tester.widget<Crop>(cropFinder);
        cropWidget.onCropped(CropSuccess(croppedMock));

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));

        // Crop screen should be popped and returnedBytes should match
        expect(find.text('قص الصورة الشخصية'), findsNothing);
        expect(returnedBytes, equals(croppedMock));
      },
    );

    testWidgets('crop failure displays error message and restores UI', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(imageBytes: testImageBytes));
      await tester.runAsync(() async {
        await Future.delayed(const Duration(milliseconds: 500));
      });
      await tester.pump();

      await tester.tap(find.text('تأكيد القص'));
      await tester.pump();

      expect(find.text('جاري معالجة الصورة...'), findsOneWidget);

      final cropFinder = find.byType(Crop);
      final cropWidget = tester.widget<Crop>(cropFinder);
      cropWidget.onCropped(const CropFailure('Processing error'));

      await tester.pump();

      // Should show error message and dismiss loading
      expect(
        find.text('تعذر قص الصورة، يرجى المحاولة مرة أخرى'),
        findsOneWidget,
      );
      expect(find.text('جاري معالجة الصورة...'), findsNothing);
    });
  });
}
