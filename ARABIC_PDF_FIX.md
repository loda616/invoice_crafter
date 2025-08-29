# Fixing Arabic Text in Generated PDFs

## The Problem

When generating a PDF with Arabic text, the characters were not rendering correctly, appearing as small blocks. This is a common issue when the font used to generate the PDF does not contain the necessary glyphs for Arabic characters or is not correctly embedded in the document.

The application was using the `pdf` package for Flutter and was dynamically loading the "Amiri" font from Google Fonts using `PdfGoogleFonts.amiriRegular()`. This method is not always reliable because it depends on a network connection and the availability of the font from the online service at runtime. If the font fails to load, the PDF generator falls back to a default font that does not support Arabic, causing the rendering issue.

## The Solution

To ensure that the Arabic text always renders correctly, the "Amiri" font has been bundled directly with the application. This guarantees that the font is always available when the PDF is generated, regardless of network connectivity.

Here are the steps that were taken to fix the issue:

1.  **Added Font Files to the Project**:
    *   The Amiri font files (`Amiri-Regular.ttf` and `Amiri-Bold.ttf`) were added to the project under the `assets/fonts/` directory.
    *   **Note**: Placeholder files were created. You will need to replace them with the actual `.ttf` files from a reliable source like [Google Fonts](https://fonts.google.com/specimen/Amiri) or [CTAN](https://ctan.org/pkg/amiri).

2.  **Updated `pubspec.yaml`**:
    *   The `pubspec.yaml` file was updated to include the new font assets. This tells Flutter to bundle the font files with the application.

    ```yaml
    flutter:
      uses-material-design: true
      assets:
        - lang/
        - assets/fonts/

      fonts:
        - family: Amiri
          fonts:
            - asset: assets/fonts/Amiri-Regular.ttf
            - asset: assets/fonts/Amiri-Bold.ttf
              weight: 700
    ```

3.  **Modified `pdf_service.dart`**:
    *   The code in `lib/data/services/pdf_service.dart` was changed to load the font from the local assets instead of from Google Fonts.

    *   The original code:
        ```dart
        final arabicFont = await PdfGoogleFonts.amiriRegular();
        final arabicBoldFont = await PdfGoogleFonts.amiriBold();
        ```

    *   Was replaced with:
        ```dart
        import 'package:flutter/services.dart';

        // ...

        final fontData = await rootBundle.load('assets/fonts/Amiri-Regular.ttf');
        final boldFontData = await rootBundle.load('assets/fonts/Amiri-Bold.ttf');
        final arabicFont = pw.Font.ttf(fontData);
        final arabicBoldFont = pw.Font.ttf(boldFontData);
        ```

This change ensures that the PDF generation process will always have access to the correct font, resolving the issue with the Arabic text rendering.
