# Lavanderia - Flutter Laundry Service Management App

A blue-and-white Flutter prototype with customer and staff/admin screens. Orders are saved locally on the device using `shared_preferences`.

## Included features

### Customer
- Enter a customer name/username (no account registration required for this local prototype).
- Select from four laundry services.
- Enter estimated weight and view the estimated price.
- Submit an order and view its status and order history.

### Staff / Admin
- Open the admin dashboard using the demo PIN `1234`.
- View all orders and filter by laundry status.
- Record the actual weight from the physical weighing scale.
- Update order status and mark payment as Paid or Unpaid.
- The final total is automatically recalculated using actual weight x service rate.

## Service rates (editable in `lib/main.dart`)
- Wash & Fold: PHP 65/kg
- Wash, Dry & Fold: PHP 85/kg
- Delicate Care: PHP 110/kg
- Comforter / Blanket: PHP 150/kg

Change the `services` list near the top of `lib/main.dart` to use your laundry shop's actual prices.

## Setup (Windows)

1. Install the Flutter SDK and Android Studio.
2. In Android Studio, install the Android SDK and an Android emulator, or connect an Android phone with USB debugging enabled.
3. Open Command Prompt / PowerShell and check the installation:
   ```bash
   flutter doctor
   ```
4. Extract this ZIP file.
5. Open a terminal in the extracted `lavanderia_flutter` folder.
6. Run:
   ```bash
   flutter pub get
   ```
7. Start an emulator or connect your phone.
8. Run:
   ```bash
   flutter run
   ```

## If you are creating a new Flutter project instead

Run:
```bash
flutter create lavanderia
```
Then replace the generated `pubspec.yaml` and `lib/main.dart` with the files in this package. Run `flutter pub get`, then `flutter run`.

## Demo login
- Customer: enter any name/username, for example `Alex`.
- Staff/Admin: choose Staff / Admin and enter PIN `1234`.

## Important limitations

- Local storage means the customer and admin screens share data only on the same app installation/device. This is not cloud synchronization and does not automatically share orders between different phones.
- The admin PIN is a demo gate, not secure production authentication. Change it before any real deployment and use a proper authentication system for a real laundry business.
- Payments are recorded manually as Paid/Unpaid. No online payment gateway is included.
- Laundry weight must be measured on a physical scale and entered by staff.
- Laundry status is updated manually by staff.
- This prototype does not include delivery scheduling or delivery tracking.
- For a classroom demo, test customer order creation and then log in as admin on the same device/emulator to update that order. Log back in as the same customer username to see the changes.
