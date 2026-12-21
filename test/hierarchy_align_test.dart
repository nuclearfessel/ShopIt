import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopped/ui/category_header.dart';

import 'support/harness.dart';

void main() {
  Future<void> pumpTotals(WidgetTester tester) => pumpShopped(
    tester,
    items: [
      fakeItem('a', 'Milk', category: 'Dairy & Eggs', price: 4.19),
      fakeItem('c', 'Eggs', checked: true, price: 3.99),
    ],
  );

  void expectTotalsPadding(WidgetTester tester) {
    final totals = tester.widget<Padding>(
      find
          .ancestor(
            of: find.textContaining('Cart total:'),
            matching: find.byType(Padding),
          )
          .first,
    );
    expect(
      totals.padding,
      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    );
  }

  void expectTotalsLineSlots(WidgetTester tester) {
    final cart = tester.widget<Text>(find.textContaining('Cart total:'));
    final previous = Theme.of(
      tester.element(find.textContaining('Cart total:')),
    ).textTheme.titleSmall!.copyWith(fontSize: 14);
    expect(
      cart.style!.fontSize! * cart.style!.height!,
      closeTo(previous.fontSize! * previous.height!, 0.01),
    );
    expect(
      tester.getSize(find.textContaining('Cart total:')).height,
      closeTo(previous.fontSize! * previous.height!, 0.5),
    );
    expect(
      tester.getTopLeft(find.textContaining('List total:')).dy,
      tester.getBottomLeft(find.textContaining('Cart total:')).dy,
    );
    expect(
      tester.getTopLeft(find.textContaining('Items in list:')).dy,
      tester.getBottomLeft(find.textContaining('Items in cart:')).dy,
    );
  }

  testWidgets('desktop totals use 12px type and keep padding and line slots', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      await pumpTotals(tester);

      expect(
        tester.widget<Text>(find.textContaining('Cart total:')).style?.fontSize,
        12,
      );
      expect(
        tester
            .widget<Text>(find.textContaining('Items in cart:'))
            .style
            ?.fontSize,
        12,
      );
      expectTotalsLineSlots(tester);
      expectTotalsPadding(tester);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('mobile totals use 12px type and keep padding and line slots', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await pumpTotals(tester);

      expect(
        tester.widget<Text>(find.textContaining('Cart total:')).style?.fontSize,
        12,
      );
      expect(
        tester
            .widget<Text>(find.textContaining('Items in cart:'))
            .style
            ?.fontSize,
        12,
      );
      expectTotalsLineSlots(tester);
      expectTotalsPadding(tester);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('shopping item names line up with their category labels', (
    tester,
  ) async {
    await pumpShopped(
      tester,
      items: [
        fakeItem('a', 'Milk', category: 'Dairy & Eggs'),
        fakeItem('b', 'Bread', category: 'Bakery'),
        fakeItem('c', 'Eggs', checked: true),
      ],
    );

    expect(
      tester.getTopLeft(find.text('Bread')).dx,
      closeTo(tester.getTopLeft(find.text('BAKERY')).dx, 1),
    );
    expect(
      tester.getTopLeft(find.text('Milk')).dx,
      closeTo(tester.getTopLeft(find.text('DAIRY & EGGS')).dx, 1),
    );
    expect(
      tester.getTopLeft(find.text('BAKERY')).dx,
      closeTo(
        tester.getTopLeft(find.byType(CategoryHeader).first).dx +
            categoryLabelInset,
        1,
      ),
    );
  });

  testWidgets('pantry item names line up with their category labels', (
    tester,
  ) async {
    await pumpShopped(
      tester,
      pantry: [fakePantryItem('p1', 'Yogurt', category: 'Dairy & Eggs')],
    );
    await tester.tap(find.byTooltip('Go to Pantry'));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Yogurt')).dx,
      closeTo(tester.getTopLeft(find.text('DAIRY & EGGS')).dx, 1),
    );
  });
}
