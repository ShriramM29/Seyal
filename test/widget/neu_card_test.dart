import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seyal/core/theme/app_colors.dart';
import 'package:seyal/shared/neu_card.dart';

void main() {
  group('NeuCard Widget Tests', () {
    // WT-001
    testWidgets('WT-001: Renders in Paper theme with raised shadow', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.light),
          home: const Scaffold(
            body: NeuCard(child: SizedBox(width: 100, height: 100)),
          ),
        ),
      );

      final container = tester.widget<Container>(find.descendant(
        of: find.byType(NeuCard),
        matching: find.byType(Container),
      ).first);

      final decoration = container.decoration as BoxDecoration;
      expect(decoration.boxShadow, isNotNull);
      expect(decoration.boxShadow!.length, 2);

      final lightShadow = decoration.boxShadow![0];
      final darkShadow = decoration.boxShadow![1];
      
      expect(lightShadow.color, kPaperTokens.shadowLight);
      expect(darkShadow.color, kPaperTokens.shadowDark);
    });

    // WT-002
    testWidgets('WT-002: Renders in AMOLED theme with raised shadow', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          home: const Scaffold(
            body: NeuCard(child: SizedBox(width: 100, height: 100)),
          ),
        ),
      );

      final container = tester.widget<Container>(find.descendant(
        of: find.byType(NeuCard),
        matching: find.byType(Container),
      ).first);

      final decoration = container.decoration as BoxDecoration;
      expect(decoration.boxShadow!.length, 2);

      final lightShadow = decoration.boxShadow![0];
      final darkShadow = decoration.boxShadow![1];
      
      expect(lightShadow.color, kAmoledTokens.shadowLight);
      expect(darkShadow.color, kAmoledTokens.shadowDark);
    });

    // WT-003
    testWidgets('WT-003: Inset variant renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.light),
          home: const Scaffold(
            body: NeuCard.inset(child: SizedBox(width: 100, height: 100)),
          ),
        ),
      );

      final container = tester.widget<Container>(find.descendant(
        of: find.byType(NeuCard),
        matching: find.byType(Container),
      ).first);

      final decoration = container.decoration as BoxDecoration;
      expect(decoration.boxShadow, isNotNull);
      expect(decoration.boxShadow!.isNotEmpty, true);
    });
  });
}
