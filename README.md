# VELO Vehicle Rental Management System (VRMS)

A multi-hub vehicle rental management platform built for Philippine rental operations using PHP, MariaDB (Third Normal Form), role-based multi-branch governance, a statutory and promotional pricing engine, and an offline-first asset and catalog layer.

---

## 1. Architecture Overview

VELO VRMS coordinates four role tiers—**Customer**, **Operations Staff**, **Branch Administrator**, and **Super Administrator**—backed by a normalized 48-table MariaDB schema grouped into four domain clusters:

1. **Identity & Personal**: Authentication, RBAC (`roles`, `permissions`, `user_roles`), customer profiles, LTO driver's license verification, and OSCA/NCDA statutory eligibility records.
2. **Fleet & Business Assets**: Normalized `vehicle_makes`, `vehicle_models`, `vehicle_categories`, `transmission_types`, `fuel_types`, `locations`, `vehicles`, and `maintenance`.
3. **Operations & Transactions**: Reservations, status history, pickup/return turnover records, inspections, damage reports, incidents, escalations, disputes, payments, receipts, and refunds.
4. **Pricing & Promotions**: `discount_types`, `discount_rules`, `promo_codes`, `holiday_calendar`, and immutable `reservation_discounts` checkout snapshots.

Database models are available in both interactive HTML and standalone documentation formats:
- Interactive 3-Model Visualizer (Conceptual / Logical 3NF / Physical): `public/database-clusters.html`
- Standalone Models: `database/models/CONCEPTUAL_MODEL.md`, `database/models/LOGICAL_MODEL_3NF.md`, `database/models/conceptual-model.svg`, and `database/models/logical-model-3nf.svg`

---

## 2. Role-Based Modules & Features

### Public & Customer Portal (`public/customer/`)
- **Fleet Catalog & Detail View (`vehicles.php`, `vehicle.php`)**: Live filtering by category, transmission, seating capacity, and hub. Displays fuel capacity, daily mileage allowance (200 km/day), excess mileage rate (PHP 12.00/km), protection tiers, security deposit holds, and live promo/statutory discount calculation.
- **Driver's License Onboarding & Verification (`register.php`, `verify-email.php`, `account-settings.php`)**: Requires LTO Driver's License Number, Expiry Date, License Card Photo upload (MIME-validated, stored under `public/uploads/licenses/` with script execution disabled), and SMTP email verification. Customers can browse the catalog immediately, while booking is gated server-side (`customer_can_reserve()`) until an administrator approves the license and while the license remains unexpired. Includes a 30-day renewal reminder.
- **Customer Dashboard & Rentals (`dashboard.php`, `my-rentals.php`, `payments.php`)**: Account standing badge, active bookings, itemized discount and VAT breakdown, payment settlement history, and official receipt numbers.
- **Standing, Disputes & Statutory Eligibility (`standing.php`, `notifications.php`, `account-settings.php`)**: Penalty point history, formal dispute submission, operational notifications, and OSCA (Senior Citizen) / NCDA (PWD) ID verification submission.

### Operations Staff Workspace (`public/staff/staff-dashboard.php`)
- **Operations Overview**: Daily KPIs for pending approvals, scheduled pickups, active rentals, and overdue returns.
- **Reservation Approvals**: Conflict validation and booking approval/rejection.
- **Pickup Turnover Desk**: Dispatch odometer and starting fuel level logging.
- **Returns & Check-in**: Return odometer and fuel logging with automatic excess mileage, fuel deficiency (PHP 65/L Gasoline, PHP 62/L Diesel), and late return surcharge calculation past the 30-minute grace period.
- **Payment Collection & Incident Desk**: Cash/transfer collection with receipt generation, damage reporting, and missed-return incident tracking.

### Branch Administrator Workspace (`public/admin/`, Hub-Scoped)
- **Hub-Locked Fleet Management (`admin-vehicles.php`)**: Manages vehicles assigned to the administrator's hub; cross-hub vehicles are read-only and protected server-side against modification, retirement, or archiving.
- **Rental Oversight (`admin-rentals.php`)**: Hub-scoped bookings, damage reviews, settlement ledger, and links to Penalties (`admin-penalties.php`), Incidents (`admin-incidents.php`), and Disputes (`admin-disputes.php`).
- **Maintenance (`admin-maintenance.php`)**: Schedules and completes servicing for hub vehicles, toggling availability status automatically.
- **Staff & Customers (`admin-users.php`)**: Approves staff accounts, reviews Driver's License card uploads (Approve / Decline / Revoke), verifies OSCA/NCDA IDs, and manages customer standing. Restricted from managing administrator roles.
- **Hub Reports & Settings (`admin-reports.php`, `admin-settings.php`)**: Localized metrics and personal account settings.

### Super Administrator Workspace (`public/admin/`, Global Scope)
- **Cross-Hub Fleet & User Governance**: Full control across all operating hubs, including promoting/suspending Branch Administrators and Super Administrators.
- **System Policies & Pricing Management (`admin-settings.php`)**: Commercial policy parameters, Operating Venue & Depot Directory, and Promo Codes / Discount Rules CRUD.
- **Audit Logging & Soft-Delete Protection**: All administrative actions write to `audit_logs`, and records with transactional history are soft-deleted to preserve relational integrity.

---

## 3. Core Engineering Modules

### Philippine Discount & Tax Engine (`includes/pricing-engine.php`)
- **Statutory Discounts (RA 9994 / RA 10754)**: 20% Senior Citizen and PWD discount with optional 12% Philippine VAT exemption (`Gross / 1.12` per BIR RR 7-2010), gated on verified, non-expired OSCA/NCDA records in `customer_eligibility_verifications`.
- **Conflict Resolution**: Automatically evaluates non-stackable statutory discounts against commercial promotions and applies whichever yields the greater customer savings.
- **Seasonal, Tiered & Voucher Promos**: Supports `holiday_calendar` rates, long-term tiers (7+ days = 10%, 30+ days = 20%), and capped voucher codes (`VELO10`, `WEEKEND500`, `HOLIDAY15`).
- **Immutable Checkout Snapshots**: Persists the rule name, rate, VAT exemption, and computed PHP discount in `reservations` and `reservation_discounts`.

### Offline-First Catalog & Local Assets (`public/api/vehicles.php`, `public/sw.js`, `public/assets/offline-catalog.js`)
- All fleet images are stored locally under `public/assets/vehicles/` with a local SVG fallback (`public/assets/img/vehicle-placeholder.svg`).
- A Service Worker and `localStorage` cache keep the catalog browsable during network interruptions.

---

## 4. Seeded Test Accounts

All seeded accounts use the password `Password123!`:

| Role | Email | Assigned Hub |
|---|---|---|
| Super Administrator | `demo.admin@velo.local` | Global (All Hubs) |
| Branch Administrator | `demo.branchadmin@velo.local` | Downtown Business Hub (Makati) |
| Operations Staff (QC) | `demo.staff@velo.local` | Main Campus Hub (Quezon City) |
| Operations Staff (Makati) | `makati.staff@velo.local` | Downtown Business Hub (Makati) |
| Customer (Standard) | `demo.customer@velo.local` | Main Campus Hub (Quezon City) |
| Customer (Verified Senior) | `makati.customer@velo.local` | Downtown Business Hub (Makati) |

---

## 5. Installation & Setup (Ubuntu XAMPP)

### 1. Configure Apache VirtualHost & Persistent Autostart
```bash
sudo bash /home/nori/Downloads/vrms/xampp/setup-autostart.sh
```

### 2. Import Base Schema (Fresh Database Only)
```bash
/opt/lampp/bin/mysql -h 127.0.0.1 -u root vrms < /home/nori/Downloads/vrms/database/schema.sql
```

### 3. Apply Migrations & Seeders
```bash
/opt/lampp/bin/mysql -h 127.0.0.1 -u root vrms < /home/nori/Downloads/vrms/database/migrations/004_3nf_discounts_and_clusters.sql
/opt/lampp/bin/mysql -h 127.0.0.1 -u root vrms < /home/nori/Downloads/vrms/database/migrations/005_license_onboarding_verification.sql
/opt/lampp/bin/mysql -h 127.0.0.1 -u root vrms < /home/nori/Downloads/vrms/database/seed_3nf_inventory.sql
```

### 4. Local Application Endpoints
- Application: `http://vrms.local/`
- 3NF Clustered Schema Visualizer: `http://vrms.local/database-clusters.html`
- Vehicle Catalog JSON API: `http://vrms.local/api/vehicles.php`

---

## 6. Project Structure

```text
vrms/
├── config.php                  # PDO connection, CSRF, RBAC, and license gate helpers
├── includes/
│   ├── pricing-engine.php      # Philippine VAT, Senior/PWD, holiday & promo engine
│   ├── mailer.php              # SMTP transactional email delivery
│   ├── payment.php             # Payment processing & receipt helpers
│   ├── workspace-sidebar.php   # Admin/Staff navigation sidebar
│   ├── customer-sidebar.php    # Customer navigation sidebar
│   └── header.php / footer.php
├── public/
│   ├── admin/                  # Admin oversight & hub management pages
│   ├── api/vehicles.php        # 3NF JSON vehicle catalog & discount API
│   ├── assets/                 # Stylesheets, offline-catalog.js, local vehicle photos
│   ├── customer/               # Customer portal pages
│   ├── staff/                  # Operations Staff workspace
│   ├── uploads/licenses/       # Protected driver's license card uploads
│   ├── workspace/              # Shared staff account settings
│   ├── database-clusters.html  # Interactive Conceptual/Logical/Physical visualizer
│   ├── database-explorer.php   # Super-Admin read-only SQL explorer
│   └── sw.js                   # Offline-first Service Worker
├── database/
│   ├── schema.sql              # Core relational schema
│   ├── migrations/             # Incremental SQL migrations (001 through 005)
│   ├── models/                 # Conceptual & Logical 3NF Markdown + SVG diagrams
│   └── seed_3nf_inventory.sql  # Idempotent fleet & Philippine discount seeder
├── tests/
│   └── integration.php         # Backend integration test suite
└── xampp/
    ├── xampp.service           # Ubuntu systemd autostart unit
    ├── setup-autostart.sh      # Autostart & permissions setup script
    └── vrms-vhost.conf         # Apache VirtualHost configuration
```
