# Smart OCR Scanner

A production-level Flutter application that scans and extracts structured information from:

* Credit/Debit Cards
* Bank Passbooks / Bank Documents

The application uses OCR (Optical Character Recognition) along with manually implemented parsing algorithms to extract meaningful structured data from noisy real-world images.

---

# Features

## Card Scanner

* Scan credit/debit cards using camera
* Extract:

  * Card Number
  * Expiry Date
  * Card Holder Name
* Luhn Algorithm validation
* Card number masking
* OCR text cleanup
* Handles OCR misreads and noisy scans

## Passbook Scanner

* Scan passbooks using camera or gallery
* Extract:

  * Account Holder Name
  * Account Number
  * IFSC Code
* Handles multiple numbers and noisy OCR text

## Additional Features

* Clean Material 3 UI
* GetX state management
* Error handling and validation
* Unit testing
* Responsive layout
* Image preview after scan

---

# Tech Stack

## Framework

* Flutter (Latest Stable Version)

## State Management

* GetX

## OCR

* Google ML Kit Text Recognition

## Packages Used

| Package                       | Purpose                 |
| ----------------------------- | ----------------------- |
| get                           | State management        |
| google_mlkit_text_recognition | OCR text extraction     |
| camera                        | Camera access           |
| image_picker                  | Gallery image selection |
| permission_handler            | Runtime permissions     |
| flutter_test                  | Unit testing            |

---

# Project Structure

```bash
lib/
│
├── core/
│
├── features/
│   ├── card_scanner/
│   └── passbook_scanner/
│
├── shared/
│
├── routes/
│
└── main.dart
```

---

# Implemented Algorithms

## 1. Luhn Algorithm

Manually implemented card validation algorithm used to verify card number validity.

## 2. Card Parsing Algorithm

Custom handwritten parser that:

* Detects different card formats
* Cleans OCR noise
* Extracts expiry dates
* Extracts card holder names
* Validates card numbers

## 3. Passbook Parsing Algorithm

Custom parser that:

* Detects IFSC patterns
* Finds likely account number
* Extracts probable account holder name
* Handles noisy OCR outputs

---

# OCR Noise Handling

The application handles common OCR mistakes:

| OCR Mistake | Corrected To |
| ----------- | ------------ |
| O           | 0            |
| I           | 1            |
| S           | 5            |

---

# Edge Cases Handled

* Blurry scans
* Partial scans
* Invalid card numbers
* Missing fields
* Multiple numbers in OCR text
* Duplicate scans
* Incorrect IFSC formats
* OCR noisy outputs

---

# Steps to Run the Project

## 1. Clone Repository

```bash
git clone YOUR_GITHUB_REPOSITORY_LINK
```

## 2. Open Project

```bash
cd smart_ocr_scanner
```

## 3. Install Dependencies

```bash
flutter pub get
```

## 4. Run Application

```bash
flutter run
```

---

# Android Permissions

The following permissions are required:

* Camera
* Storage / Photos

These are already configured in:

* AndroidManifest.xml

---

# Running Tests

Run all unit tests:

```bash
flutter test
```

Included tests:

* Card parser tests
* Passbook parser tests
* Luhn validation tests

---

# APK Build

Generate release APK:

```bash
flutter build apk --release
```

Generated APK location:

```bash
build/app/outputs/flutter-apk/app-release.apk
```

---

# Assumptions Made

* OCR text quality is reasonably readable
* Card holder name appears in uppercase format
* Account numbers are numeric and longer than normal transaction IDs
* IFSC codes follow standard Indian banking format
* Internet connection is not required

---

# Limitations

* Extremely blurry images may fail OCR detection
* Handwritten passbooks are not fully supported
* Some uncommon card layouts may not parse correctly
* OCR accuracy depends on image quality and lighting

---

# What Was Skipped and Why

| Skipped Feature                      | Reason                                   |
| ------------------------------------ | ---------------------------------------- |
| Real-time scanning overlay detection | Time limitation                          |
| Automatic image cropping             | Requires advanced image processing       |
| Local scan history database          | Optional feature outside core assignment |
| iOS support testing                  | Android was mandatory                    |
| AI-based OCR correction              | Assignment required manual parsing       |

---

# Future Improvements

* Real-time card boundary detection
* AI-assisted OCR cleanup
* Scan history using local database
* Better low-light image enhancement
* Multi-language document support

---

# Screenshots

## Home Screen

(Add screenshot here)

## Card Scanner Screen

(Add screenshot here)

## Passbook Scanner Screen

(Add screenshot here)

## Extracted Results Screen

(Add screenshot here)

---

# Code Quality

This project follows:

* Clean Architecture
* Null Safety
* Reusable Widgets
* Proper Error Handling
* Feature-based Structure
* Production-level Folder Organization
