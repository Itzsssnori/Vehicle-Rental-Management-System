# VELO VRMS — Logical Data Model (3NF LDM)

**Level 2: Third Normal Form (3NF) Relational Design**
Resolves every Many-to-Many (`M:N`) relationship into associative junction tables (`user_roles`, `reservation_discounts`), removes all transitive dependencies via lookup tables (`vehicle_makes`, `vehicle_models`, `transmission_types`, `fuel_types`), and specifies every Primary Key (`PK`), Foreign Key (`FK`), and Unique Key (`UQ`).

---

## Logical 3NF ER Diagram

```mermaid
erDiagram
    users ||--o| customer_profiles : "1:1 profile"
    users ||--o{ customer_eligibility_verifications : "1:N verifies"
    users ||--o{ user_roles : "1:N assigned"
    roles ||--o{ user_roles : "1:N grants"
    locations ||--o{ users : "1:N scopes"
    locations ||--o{ vehicles : "1:N stations"

    vehicle_makes ||--o{ vehicle_models : "1:N manufactures"
    vehicle_categories ||--o{ vehicle_models : "1:N classifies"
    vehicle_models ||--o{ vehicles : "1:N defines specs"
    transmission_types ||--o{ vehicles : "1:N equips"
    fuel_types ||--o{ vehicles : "1:N powers"
    vehicles ||--o{ maintenance : "1:N serviced"

    users ||--o{ reservations : "1:N books"
    vehicles ||--o{ reservations : "1:N reserved in"
    reservations ||--o| rentals : "1:1 dispatches"
    rentals ||--o| pickup_records : "1:1 checkout"
    rentals ||--o| return_records : "1:1 checkin"
    rentals ||--o{ damage_reports : "1:N logs"
    reservations ||--o{ payments : "1:N settled by"
    payments ||--o| payment_receipts : "1:1 issues"

    discount_types ||--o{ discount_rules : "1:N categorizes"
    discount_rules ||--o{ holiday_calendar : "1:N triggers"
    discount_rules ||--o{ promo_codes : "1:N redeemed via"
    reservations ||--o{ reservation_discounts : "1:N snapshots"
    discount_rules ||--o{ reservation_discounts : "1:N referenced by"
    promo_codes ||--o{ reservation_discounts : "1:N used in"
    customer_eligibility_verifications ||--o{ reservation_discounts : "1:N authorizes"
```

---

## 3NF Normalization Summary

| Normal Form | Rule Enforced in VELO VRMS | Concrete Example |
|---|---|---|
| **1NF** | Atomic values, no repeating groups | Multiple roles moved to `user_roles`; multiple discounts moved to `reservation_discounts` |
| **2NF** | No partial dependencies on composite keys | Every associative/junction table stores only attributes dependent on its full key (`reservation_discounts` stores computed savings for that exact booking-rule pair) |
| **3NF** | No transitive dependencies between non-key attributes | Eliminated `brand -> model -> category/seats` by extracting `vehicle_makes`, `vehicle_models`, `transmission_types`, and `fuel_types`; extracted `customer_profiles` and `customer_eligibility_verifications` out of `users` |

---

## Normalized Entities & Keys by Cluster

### Cluster 1: Identity & Personal
- **`users`**: `id (PK)`, `location_id (FK -> locations)`, `name`, `email (UQ)`, `password_hash`, `account_status`
- **`roles`**: `id (PK)`, `name (UQ)`
- **`user_roles`** *(Resolves User M:N Role)*: `user_id (PK, FK -> users)`, `role_id (PK, FK -> roles)`, `assigned_by (FK -> users)`
- **`customer_profiles`**: `id (PK)`, `user_id (FK, UQ -> users)`, `date_of_birth`, `drivers_license_number (UQ)`, `license_expiry_date`, `license_image_path`, `license_status (unsubmitted/pending/approved/declined)`, `license_reviewed_by (FK -> users)`, `license_reviewed_at`, `license_decline_reason`, `emergency_contact_name`, `emergency_contact_phone`
- **`customer_eligibility_verifications`**: `id (PK)`, `user_id (FK -> users)`, `eligibility_type (UQ)`, `id_number (UQ)`, `issuing_authority`, `expiry_date`, `verification_status`, `verified_by (FK -> users)`

### Cluster 2: Fleet & Business Assets
- **`locations`**: `id (PK)`, `name (UQ)`, `city`, `address`, `phone`, `status`
- **`vehicle_categories`**: `id (PK)`, `name (UQ)`, `description`
- **`vehicle_makes`**: `id (PK)`, `name (UQ)`, `country_of_origin`
- **`vehicle_models`**: `id (PK)`, `make_id (FK -> vehicle_makes)`, `category_id (FK -> vehicle_categories)`, `name (UQ per make)`, `default_seats`, `default_fuel_capacity_liters`
- **`transmission_types`**: `id (PK)`, `code (UQ)`, `label (UQ)`
- **`fuel_types`**: `id (PK)`, `code (UQ)`, `label (UQ)`, `surcharge_per_liter`
- **`vehicles`**: `id (PK)`, `model_id (FK -> vehicle_models)`, `category_id (FK -> vehicle_categories)`, `transmission_type_id (FK -> transmission_types)`, `fuel_type_id (FK -> fuel_types)`, `home_location_id (FK -> locations)`, `current_location_id (FK -> locations)`, `plate_number (UQ)`, `daily_rate`, `mileage`, `status`
- **`maintenance`**: `id (PK)`, `vehicle_id (FK -> vehicles)`, `description`, `start_date`, `end_date`, `maintenance_status`, `cost`, `created_by (FK -> users)`

### Cluster 3: Operations & Transactions
- **`reservations`**: `id (PK)`, `reference_number (UQ)`, `customer_id (FK -> users)`, `vehicle_id (FK -> vehicles)`, `pickup_location_id (FK -> locations)`, `return_location_id (FK -> locations)`, `requested_pickup_at`, `requested_return_at`, `base_amount`, `subtotal_before_tax`, `vat_rate`, `vat_amount`, `vat_exempt_amount`, `discount_amount`, `final_total`, `status`
- **`rentals`**: `id (PK)`, `reservation_id (FK, UQ -> reservations)`, `customer_id (FK -> users)`, `vehicle_id (FK -> vehicles)`, `picked_up_at`, `due_at`, `returned_at`, `status`
- **`pickup_records`** / **`return_records`**: `id (PK)`, `rental_id (FK -> rentals)`, `odometer_out / odometer_in`, `fuel_level_out / fuel_level_in`, `inspected_by (FK -> users)`
- **`damage_reports`**: `id (PK)`, `rental_id (FK -> rentals)`, `description`, `estimated_cost`, `status`, `reported_by (FK -> users)`
- **`payments`** & **`payment_receipts`**: `id (PK)`, `reservation_id (FK -> reservations)`, `amount`, `method`, `receipt_number (UQ)`

### Cluster 4: Pricing & Promotions
- **`discount_types`**: `id (PK)`, `code (UQ)`, `label`, `is_statutory`, `requires_id_verification`
- **`discount_rules`**: `id (PK)`, `discount_type_id (FK -> discount_types)`, `name`, `calculation_mode`, `discount_value`, `max_discount_cap`, `vat_exempt_eligible`, `min_rental_days`, `is_stackable`, `priority`, `is_active`
- **`holiday_calendar`**: `id (PK)`, `holiday_name`, `holiday_date`, `promo_start_date`, `promo_end_date`, `discount_rule_id (FK -> discount_rules)`
- **`promo_codes`**: `id (PK)`, `code (UQ)`, `discount_rule_id (FK -> discount_rules)`, `max_redemptions`, `current_redemptions`, `per_customer_limit`, `is_active`
- **`reservation_discounts`** *(Resolves Reservation M:N Discount Rule with Immutable Receipt Snapshot)*: `id (PK)`, `reservation_id (FK -> reservations)`, `discount_rule_id (FK -> discount_rules)`, `promo_code_id (FK -> promo_codes)`, `eligibility_verification_id (FK -> customer_eligibility_verifications)`, `snapshot_rule_name`, `snapshot_rate`, `computed_discount_amount`, `computed_vat_exemption`
