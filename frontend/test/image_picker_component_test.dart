import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/components/image_picker_component.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  testWidgets('selected image hides its internal filename', (tester) async {
    final imageBytes = (await rootBundle.load('assets/images/agriai_logo.png'))
        .buffer
        .asUint8List();
    final filename = 'scaled_1e67e033-a173-45f2-b527-5fda1df.jpg';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ImagePickerComponent(
            selectedImageBytes: imageBytes,
            selectedFilename: filename,
            onImageSelected: (_, _) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Selected leaf image'), findsOneWidget);
    expect(find.text(filename), findsNothing);
  });

  testWidgets('gallery button requests and returns a real selected image', (
    tester,
  ) async {
    final imageBytes = Uint8List.fromList([1, 2, 3, 4]);
    ImageSource? requestedSource;
    Uint8List? selectedBytes;
    String? selectedFilename;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ImagePickerComponent(
            pickImage: (source) async {
              requestedSource = source;
              return XFile.fromData(imageBytes, path: 'leaf-photo.jpg');
            },
            onImageSelected: (bytes, filename) {
              selectedBytes = bytes;
              selectedFilename = filename;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();

    expect(requestedSource, ImageSource.gallery);
    expect(selectedBytes, imageBytes);
    expect(selectedFilename, 'leaf-photo.jpg');
  });

  testWidgets('canceling the system picker leaves the form unchanged', (
    tester,
  ) async {
    var selected = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ImagePickerComponent(
            pickImage: (_) async => null,
            onImageSelected: (_, _) => selected = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();

    expect(selected, isFalse);
    expect(find.text('Could not open image picker.'), findsNothing);
  });
}
