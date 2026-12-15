# VELO VRMS — Conceptual Data Model (CDM)

**Level 1: DBMS-Independent Business View**
Identifies core business entities and high-level relationships across the 4 operational domains. Contains **no SQL data types, no foreign keys, and no junction tables** (Many-to-Many relationships are shown conceptually before relational decomposition).

---

## Conceptual ER Diagram

```mermaid
erDiagram
    ACCOUNT }o--o{ ROLE : "assigned (M:N)"
    ACCOUNT ||--o| STATUTORY_PRIVILEGE : "verifies Senior/PWD"
    OPERATING_HUB ||--o{ ACCOUNT : "scopes staff/admin"
    OPERATING_HUB ||--o{ VEHICLE : "stations"
    VEHICLE ||--o{ MAINTENANCE : "undergoes"
    ACCOUNT ||--o{ RESERVATION : "requests"
    VEHICLE ||--o{ RESERVATION : "booked in"
    RESERVATION ||--o| RENTAL : "fulfills"
    RENTAL ||--o{ DAMAGE_INCIDENT : "records"
    RESERVATION ||--o{ PAYMENT : "settled by"
    RESERVATION }o--o{ DISCOUNT_POLICY : "receives (M:N)"
    HOLIDAY_CALENDAR ||--o{ DISCOUNT_POLICY : "activates"
```

---

## Business Entities & Rules by Domain Cluster

### Cluster 1: Identity & Personal
| Entity | Purpose | Key Business Rules |
|---|---|---|
| **Account** | Any person using VELO (Customer, Operations Staff, Branch Admin, Super Admin) | Identified by unique email (verified via SMTP); customers must upload an LTO Driver's License card photo & expiry date for admin approval before renting (browse-only while pending, declined, or expired) |
| **Role** | Defines system authority boundaries | Four tiers: Customer, Operations Staff, Branch Admin, Super Admin |
| **Statutory Privilege** | Philippine Senior Citizen (RA 9994) or PWD (RA 10754) eligibility | Must be verified against an official OSCA/NCDA ID before granting 20% + VAT exemption |

### Cluster 2: Fleet & Business Assets
| Entity | Purpose | Key Business Rules |
|---|---|---|
| **Operating Hub** | Regional physical depot (Quezon City, Makati, Pasay/NAIA) | Scopes Branch Admins, Staff, and stationed Vehicles |
| **Vehicle** | Physical rental asset with daily rate, category, and specs | Stationed at one Operating Hub; cannot be double-booked within a 2-hour turnaround buffer |
| **Maintenance** | Scheduled or active mechanical servicing | Automatically pauses vehicle availability while in service |

### Cluster 3: Operations & Transactions
| Entity | Purpose | Key Business Rules |
|---|---|---|
| **Reservation** | Customer booking request for a Vehicle and date range | Transitions through Pending -> Confirmed -> Fulfilled or Cancelled |
| **Rental** | Active vehicle handoff after Staff dispatch | Logs pickup/return odometer readings, fuel levels, and 30-minute grace period |
| **Damage / Incident** | Physical vehicle damage or missed-return escalation | Reviewed by Operations Staff and Administration for charge or waiver |
| **Payment** | Financial settlement (Cash, Bank Transfer, Online) | Produces an official receipt and updates reservation balance |

### Cluster 4: Pricing & Promotions
| Entity | Purpose | Key Business Rules |
|---|---|---|
| **Discount Policy** | Statutory (20% Senior/PWD), Long-Term (7+/30+ days), Holiday, or Voucher rules | Statutory discounts do not stack with commercial promos; highest total savings wins |
| **Holiday Calendar** | Official Philippine holiday promo windows | Automatically activates seasonal discounts during Christmas, Holy Week, Independence Day, New Year |
