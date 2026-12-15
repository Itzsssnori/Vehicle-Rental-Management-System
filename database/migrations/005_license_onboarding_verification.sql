-- ============================================================================
-- Migration 005: Driver's License Onboarding Photo & Admin Review Workflow
-- Extends Cluster 1 table `customer_profiles` (strictly 3NF)
-- ============================================================================

ALTER TABLE customer_profiles
  ADD COLUMN IF NOT EXISTS license_image_path VARCHAR(255) DEFAULT NULL AFTER license_expiry_date,
  ADD COLUMN IF NOT EXISTS license_status ENUM('unsubmitted', 'pending', 'approved', 'declined') NOT NULL DEFAULT 'unsubmitted' AFTER license_image_path,
  ADD COLUMN IF NOT EXISTS license_reviewed_by INT DEFAULT NULL AFTER license_status,
  ADD COLUMN IF NOT EXISTS license_reviewed_at DATETIME DEFAULT NULL AFTER license_reviewed_by,
  ADD COLUMN IF NOT EXISTS license_decline_reason VARCHAR(255) DEFAULT NULL AFTER license_reviewed_at;

ALTER TABLE customer_profiles
  ADD CONSTRAINT fk_cp_license_reviewer FOREIGN KEY IF NOT EXISTS (license_reviewed_by) REFERENCES users(id) ON DELETE SET NULL;

-- Pre-approve existing demo customers so live presentation bookings work immediately
INSERT INTO customer_profiles (user_id, drivers_license_number, license_expiry_date, license_status, license_reviewed_by, license_reviewed_at)
SELECT id, 'N01-24-008421', '2029-12-31', 'approved', 49, NOW()
FROM users WHERE email = 'demo.customer@velo.local'
ON DUPLICATE KEY UPDATE license_status = 'approved', license_reviewed_at = NOW();

INSERT INTO customer_profiles (user_id, drivers_license_number, license_expiry_date, license_status, license_reviewed_by, license_reviewed_at)
SELECT id, 'N02-23-019542', '2028-11-30', 'approved', 49, NOW()
FROM users WHERE email = 'makati.customer@velo.local'
ON DUPLICATE KEY UPDATE license_status = 'approved', license_reviewed_at = NOW();
