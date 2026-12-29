import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/screens/farmer_market_prices_screen.dart';

void main() {
  group('Farmer.in mandi-price feed parsing', () {
    test('reads a list of crop market prices and common price aliases', () {
      final payload = jsonDecode('''
        {
          "data": [
            {
              "commodity_name": "Wheat",
              "market_name": "Ahmedabad",
              "district": "Ahmedabad",
              "variety": "Lokwan",
              "modal_price": "2,450",
              "min_price": 2300,
              "max_price": 2600,
              "arrival_date": "2026-12-27"
            }
          ]
        }
      ''');

      final rows = MarketPrice.parse(payload)
          .map(MarketPrice.fromJson)
          .toList();
      expect(rows, hasLength(1));
      expect(rows.single.crop, 'Wheat');
      expect(rows.single.market, 'Ahmedabad');
      expect(rows.single.modal, 2450);
      expect(rows.single.minimum, 2300);
      expect(rows.single.maximum, 2600);
      expect(rows.single.date, DateTime(2026, 12, 27));
    });

    test('accepts a top-level array and gracefully handles unknown fields', () {
      final rows = MarketPrice.parse([
        {'crop': 'Cotton', 'market': 'Rajkot', 'price': '₹ 6,800 / qtl'},
      ]).map(MarketPrice.fromJson).toList();

      expect(rows.single.crop, 'Cotton');
      expect(rows.single.modal, 6800);
      expect(MarketPrice.parse({'ok': true}), isEmpty);
    });
  });
}
