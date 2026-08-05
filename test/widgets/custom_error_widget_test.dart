import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:products/widgets/stateMessageWidget.dart';

void main() {
  group('CustomErrorWidget Widget Test', () {
    testWidgets('renders title and error message correctly', (WidgetTester tester) async {
      // 1. Arrange & Act: สร้าง Widget และแสดงผลบน Screen จำลองด้วย pumpWidget
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomErrorWidget(
              title: 'เกิดข้อผิดพลาด',
              errorMessage: 'ไม่สามารถ เชื่อมต่อ เซิร์ฟเวอร์ ได้',
            ),
          ),
        ),
      );

      // 2. Assert: ค้นหาด้วย Finder และตรวจสอบด้วย Matcher
      expect(find.text('เกิดข้อผิดพลาด'), findsOneWidget);
      expect(find.text('ไม่สามารถ เชื่อมต่อ เซิร์ฟเวอร์ ได้'), findsOneWidget);
      
      // ตรวจสอบว่าไม่มีปุ่มลองใหม่ เนื่องจากไม่ได้ส่ง onRetry
      expect(find.text('ลองใหม่อีกครั้ง'), findsNothing);
    });

    testWidgets('shows retry button and responds to tap interaction', (WidgetTester tester) async {
      bool isRetried = false;

      // 1. Arrange & Act: Render widget พร้อมส่ง callback onRetry
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomErrorWidget(
              errorMessage: 'เกิดข้อผิดพลาดบางอย่าง',
              onRetry: () {
                isRetried = true;
              },
            ),
          ),
        ),
      );

      // 2. Assert Initial State: ตรวจสอบว่ามีปุ่ม 'ลองใหม่อีกครั้ง' ปรากฏอยู่
      final retryButton = find.text('ลองใหม่อีกครั้ง');
      expect(retryButton, findsOneWidget);
      expect(isRetried, isFalse);

      // 3. Act Interaction: จำลองการกดปุ่มด้วย tester.tap
      await tester.tap(retryButton);

      // Rebuild UI หลังจากเกิด event
      await tester.pump();

      // 4. Assert Final State: ตรวจสอบว่า callback ถูกทำงานเรียบร้อย
      expect(isRetried, isTrue);
    });
  });
}
