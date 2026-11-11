import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itqan/core/widgets/empty_state_widget.dart';

void main() {
  testWidgets(
    'EmptyStateWidget renders title, subtitle, icon, and handles action tap',
    (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateWidget(
              icon: Icons.school_outlined,
              title: 'لا يوجد طلبة',
              subtitle: 'قم بإضافة طلبة جدد للبدء',
              actionLabel: 'إضافة طالب',
              actionIcon: Icons.add,
              onAction: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('لا يوجد طلبة'), findsOneWidget);
      expect(find.text('قم بإضافة طلبة جدد للبدء'), findsOneWidget);
      expect(find.byIcon(Icons.school_outlined), findsOneWidget);
      expect(find.text('إضافة طالب'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);

      await tester.tap(find.text('إضافة طالب'));
      expect(tapped, isTrue);
    },
  );
}
