# LAVANDERIA
LAUNDRY DAY, MADE EASIER
# LAVANDERIA 🧺
### Laundry Service Management Application

**Making laundry transactions simpler, faster, and more organized.**

Lavanderia is a mobile-based Laundry Service Management Application developed using **Flutter and Dart**. It is designed to help customers place laundry orders, calculate estimated costs, and monitor their laundry progress. It also provides laundry staff and administrators with tools to manage customer orders, update service prices, monitor sales, and manage inventory.

The name **Lavanderia** is inspired by *lavare*, a Latin word meaning "to wash."

---

## 📱 Project Overview

Lavanderia aims to make basic laundry shop transactions more convenient and organized through a mobile application. It reduces the need for entirely handwritten records by allowing customers to submit their laundry orders digitally while providing staff with an organized dashboard for managing daily operations.

The application has two main user roles:

- **Customer** – Can create an account, log in, select laundry services, enter laundry details, view estimated costs, place orders, and track order progress.
- **Admin / Laundry Staff** – Can manage customer orders, record actual laundry weight, update order statuses, manage service prices and inventory, and monitor sales and revenue.

The application uses a simple blue-themed interface designed to make its features easy to understand and navigate.

## ✨ Core Features

### 1. Customer Account and Login

- Customer registration and login.
- Password visibility toggle.
- Account validation to prevent duplicate usernames.
- Separate access for customers and admin/staff.
- Admin/staff access through a designated PIN.

### 2. Customer Home Dashboard

- Displays available laundry services and their current prices.
- Provides access to placing new orders and viewing previous orders.
- Shows a simple and organized interface for customer navigation.

### 3. Laundry Service Selection

Customers can choose from four available laundry services:

| Laundry Service | Default Price per Kilogram |
|---|---:|
| Wash & Dry | ₱65.00 |
| Wash, Dry & Fold | ₱85.00 |
| Delicate Care | ₱110.00 |
| Comforter / Blanket | ₱150.00 |

The prices are initially set by the application and can be modified by the administrator through the Price Management feature.

### 4. Laundry Weight and Price Calculation

Customers enter the estimated laundry weight in kilograms. The application calculates the estimated service cost based on the selected service and its current price per kilogram.

**Formula:**

`Estimated Total = Estimated Weight × Price per Kilogram`

**Sample Calculation:**

| Detail | Example |
|---|---:|
| Selected Service | Wash & Dry |
| Estimated Weight | 5 kg |
| Price per Kilogram | ₱65.00 |
| Estimated Total | **₱325.00** |

The estimated amount may change after staff records the actual laundry weight using a physical weighing scale.

### 5. Order Placement and Confirmation

Customers can submit laundry orders by providing the required information.

Each order includes:

- Customer name
- Contact number
- Address
- Selected laundry service
- Estimated laundry weight
- Price per kilogram
- Estimated total amount
- Fulfillment preference
- Payment method
- Order date and time

The application validates required information before allowing an order to be submitted.

### 6. Actual Weight Recording

Laundry staff can record the actual laundry weight after physically weighing the customer's clothes.

The application uses the actual recorded weight to calculate the final laundry cost based on the selected service's price per kilogram.

This helps ensure that the final amount reflects the actual weight processed by the laundry shop.

### 7. My Orders and Laundry Status Tracking

Customers can view their submitted orders and monitor their current progress.

**Available Order Statuses:**

| Status | Description |
|---|---|
| Order Received | The customer's order has been successfully submitted. |
| Weighing | Staff is checking and recording the actual laundry weight. |
| Washing | The laundry is currently being washed. |
| Drying | The laundry is undergoing the drying process. |
| Ready for Pickup | The laundry is ready for the customer to collect. |
| Completed | The laundry transaction has been completed. |

Order statuses are manually updated by the laundry staff through the Admin Dashboard.

### 8. Payment Management

The application provides two payment method options:

- **Cash** – Payment is made directly at the laundry shop.
- **Online Payment (Demo)** – A demonstration option for selecting online payment.

Staff can manually update the payment status of an order as **Paid** or **Unpaid**.

The application does not process actual online payments or connect to a payment gateway.

### 9. Admin Dashboard and Order Management

The Admin Dashboard provides laundry staff with an organized view of customer transactions.

Administrators can:

- View all submitted customer orders.
- Search and filter orders.
- Inspect complete order details.
- View customer contact information and address.
- Record actual laundry weight.
- Update laundry order statuses.
- Edit or delete orders.
- Monitor payment status.
- View sales and revenue summaries.

### 10. Service Price Management

Administrators can modify the price per kilogram of each laundry service.

- View the current price of each service.
- Edit service prices.
- Save updated prices.
- Automatically reflect updated prices on the customer side.

Changes are saved locally and are used for new orders. Previously submitted orders retain their original price information.

### 11. Inventory Management

The application includes an inventory management feature for monitoring laundry shop supplies.

Administrators can manage inventory records and monitor available supplies through the Admin Dashboard.

### 12. Sales and Revenue Summary

The Admin Dashboard provides a summary of laundry transactions and revenue to help staff monitor the shop's business activity.

---

## 🔄 Application Workflow

### Customer Workflow

1. Open the Lavanderia application.
2. Register a new account or log in.
3. Access the Customer Dashboard.
4. View the available laundry services and prices.
5. Select a laundry service.
6. Enter the estimated laundry weight.
7. Provide the required contact number and address.
8. Select the fulfillment preference and payment method.
9. Review the estimated total amount and order details.
10. Submit the laundry order.
11. View the submitted order under My Orders.
12. Monitor the laundry status until completion.
13. Collect the laundry when it is ready.

### Admin / Laundry Staff Workflow

1. Open the Lavanderia application.
2. Access the Admin Dashboard using the staff PIN.
3. View submitted customer orders.
4. Select an order to inspect its details.
5. Record the actual laundry weight using the physical weighing scale.
6. Review the automatically calculated final amount.
7. Update the order status as the laundry is processed.
8. Update the payment status as Paid or Unpaid.
9. Mark the order as Completed after the transaction is finished.
10. Manage service prices and inventory when necessary.
11. Monitor the sales and revenue summary.

---

## 🖥️ Main Application Screens

| Screen | Description |
|---|---|
| Login and Registration | Allows customers to create accounts and log in. |
| Customer Dashboard | Displays available laundry services and navigation options. |
| New Order Screen | Allows customers to select services and submit laundry details. |
| My Orders | Displays the customer's submitted orders and their statuses. |
| Order Details | Shows the complete information about a laundry transaction. |
| Admin Dashboard | Provides an overview of laundry shop operations. |
| Order Management | Allows staff to view, edit, delete, and manage customer orders. |
| Price Management | Allows administrators to modify laundry service rates. |
| Inventory Management | Allows staff to manage laundry shop inventory records. |
| Sales and Revenue Summary | Displays sales and revenue information. |

## 🎨 UI Design and User Experience

Lavanderia uses a clean and simple blue-themed interface to create a consistent experience for customers and laundry staff.

**Main design colors:**

- Navy Blue – `#123B68`
- Blue – `#2878C8`
- Pale Blue – `#EAF4FF`
- Light Background – `#F5F8FC`

**Design priorities:**

- Simple and understandable navigation.
- Clearly labeled buttons and forms.
- Organized order cards and transaction details.
- Readable laundry prices and weight information.
- Visible order status indicators.
- Consistent colors, spacing, and screen layouts.
- Input validation to prevent incomplete or invalid information.

The design focuses on making common laundry transactions easy to complete without unnecessary steps.

## 🛠️ Development Tools and Technologies

| Tool / Technology | Purpose |
|---|---|
| Flutter | Framework used to develop the mobile application. |
| Dart | Programming language used to implement application features. |
| Visual Studio Code | Code editor used for writing and managing the source code. |
| Android Studio | Used for Android SDK configuration and emulator setup. |
| Android Emulator | Used to run and test the mobile application. |
| SharedPreferences | Used for local data storage, including accounts, orders, and service prices. |

## 📂 Project Structure

The current implementation is primarily organized in a Flutter project, with its main application code located in `lib/main.dart`.

```text
lavanderia_flutter/
├── android/
├── lib/
│   └── main.dart
├── test/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## 🗄️ Data Management

Lavanderia uses local storage through the SharedPreferences package to save application information on the device.

The application stores information such as:

- Customer account records.
- Laundry order records.
- Selected laundry services.
- Estimated and actual laundry weights.
- Service prices.
- Order statuses.
- Payment statuses.
- Inventory records.

This allows the application to retain saved information when it is closed and reopened on the same device.

However, the current implementation does not use a centralized online database or provide automatic synchronization between multiple devices.

## 🧪 Testing and Quality Assurance

The application is tested to ensure that its main functions work correctly.

**Testing areas include:**

- Customer registration and login.
- Admin/staff PIN access.
- Password visibility toggle.
- Required-field validation.
- Contact number validation.
- Laundry service selection.
- Estimated laundry price calculation.
- Actual weight recording and final price calculation.
- Successful order submission.
- Customer order history and status tracking.
- Admin order management.
- Service price modification and saving.
- Inventory management.
- Payment status updates.
- Display of sales and revenue summaries.
- Local data persistence.

## 🎬 Suggested Showcase Video Walkthrough

1. **Introduction** – Present the Lavanderia logo and application name.
2. **Login and Registration** – Demonstrate customer account access.
3. **Customer Dashboard** – Show the available laundry services and prices.
4. **New Laundry Order** – Demonstrate selecting a service and entering laundry details.
5. **Price Calculation** – Show how the application calculates the estimated cost.
6. **Order Submission** – Demonstrate reviewing and submitting a laundry order.
7. **My Orders** – Show how customers can monitor their laundry progress.
8. **Admin Dashboard** – Demonstrate accessing the staff side of the application.
9. **Order Management** – Show how staff inspect orders, record actual weight, and update statuses.
10. **Price Management** – Demonstrate changing a service price and showing the updated rate.
11. **Inventory Management** – Present the inventory section.
12. **Sales and Revenue** – Show the administrative sales summary.
13. **Closing** – End with the Lavanderia logo and project tagline.

## 📌 Project Scope and Limitations

### Scope

Lavanderia focuses on basic laundry service and transaction management. Its main functions include:

1. Customer account registration and login.
2. Laundry service selection.
3. Estimated laundry weight input and price calculation.
4. Customer order placement and confirmation.
5. Required customer contact number and address collection.
6. Actual laundry weight recording by staff.
7. Automatic final price calculation based on actual weight.
8. Customer order history and status tracking.
9. Admin order management.
10. Editable laundry service prices.
11. Inventory management.
12. Sales and revenue monitoring.
13. Payment status management.

### Limitations

1. Laundry weight is measured using a physical weighing scale and manually entered by staff.
2. The application calculates the estimated cost based on the estimated weight and the final cost based on the actual recorded weight.
3. Online Payment is for demonstration purposes only. No actual payment gateway is integrated.
4. Staff manually update laundry statuses.
5. The application does not provide an actual delivery service or delivery scheduling.
6. The application uses local device storage and does not currently support centralized online database synchronization.
7. The application focuses on essential laundry shop operations rather than advanced business management functions.

## 🔮 Possible Future Enhancements

The following features may be considered for future versions:

- Cloud database integration and multi-device synchronization.
- Digital receipts and printable order summaries.
- Daily, weekly, and monthly transaction reports.
- Customer notifications when laundry is ready for pickup.
- Improved inventory reports and low-stock notifications.
- More advanced customer account management.
- Secure online payment integration.
- Backup and recovery of application records.

## 👥 Project Members

| Member | Role |
|---|---|
| **Aytona, Kimberlyn C.** | UI/UX Designer / Project Manager / Documentation |
| **Relativo, Kristine Mae R.** | Lead Developer / Flutter Developer / Testing and Quality Assurance |

---

## LAVANDERIA 🧺

**Laundry day, made easier.**

*IT 331 – Application Development and Emerging Technologies*  
*Computer Science Department*  
*1st Semester, AY 2026–2027*
