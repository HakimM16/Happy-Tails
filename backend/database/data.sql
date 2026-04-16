-- =============================================================
-- DATA
-- Three accounts: sarah (owner), james (minder), emma (support)
-- All passwords: test1234
-- Password hash format: salt_hex:scrypt_derived_key_hex
-- Regenerate with:
--   node -e "const c=require('crypto');const s=c.randomBytes(16).toString('hex');
--            c.scrypt('test1234',s,64,(e,k)=>console.log(s+':'+k.toString('hex')));"
-- =============================================================

SET FOREIGN_KEY_CHECKS = 0;

-- ─── Users ───────────────────────────────────────────────────
INSERT INTO USER (userID, username, passwordHash, phoneNumber) VALUES
  ('u-admin-001',  'admin',    'happytails-fixed-salt:89d65491f3da3e867c27348a9f408104f84b1af1179ad9113495122062f1d8213eddb1e227472e6089f7534c6fc0d8495985a609f3375efcc070b61a462e5b20', '07700900000'),
  ('u-owner-001',  'sarah_o',  'happytails-fixed-salt:b9d4820593b7d18f366c8f50478d3610bdd0f2cd70913c4a928a087892adce30b0ac6518780ba134c0eadefaf88b90579d2a85ef30d99ff58487a975ac01cc8b', '07700900001'),
  ('u-minder-001', 'james_m',  'happytails-fixed-salt:b9d4820593b7d18f366c8f50478d3610bdd0f2cd70913c4a928a087892adce30b0ac6518780ba134c0eadefaf88b90579d2a85ef30d99ff58487a975ac01cc8b', '07700900002'),
  ('u-minder-002', 'olivia_m', 'happytails-fixed-salt:b9d4820593b7d18f366c8f50478d3610bdd0f2cd70913c4a928a087892adce30b0ac6518780ba134c0eadefaf88b90579d2a85ef30d99ff58487a975ac01cc8b', '07700900004'),
  ('u-support-001','emma_s',   'happytails-fixed-salt:b9d4820593b7d18f366c8f50478d3610bdd0f2cd70913c4a928a087892adce30b0ac6518780ba134c0eadefaf88b90579d2a85ef30d99ff58487a975ac01cc8b', '07700900003');

-- If these users already exist in the database, run this instead of re-seeding.
UPDATE USER
SET passwordHash = 'happytails-fixed-salt:b9d4820593b7d18f366c8f50478d3610bdd0f2cd70913c4a928a087892adce30b0ac6518780ba134c0eadefaf88b90579d2a85ef30d99ff58487a975ac01cc8b'
WHERE userID IN ('u-owner-001', 'u-minder-001', 'u-minder-002', 'u-support-001');

UPDATE USER
SET passwordHash = 'happytails-fixed-salt:89d65491f3da3e867c27348a9f408104f84b1af1179ad9113495122062f1d8213eddb1e227472e6089f7534c6fc0d8495985a609f3375efcc070b61a462e5b20'
WHERE userID = 'u-admin-001';

-- ─── User Profiles ───────────────────────────────────────────
INSERT INTO USER_PROFILE (profileID, userID, firstName, lastName, address, city, postcode, email) VALUES
  ('pr-admin-001',  'u-admin-001',  'Admin',  'User',     NULL,              'London', NULL,     'admin@happytails.com'),
  ('pr-owner-001',  'u-owner-001',  'Sarah',  'Thompson', '12 Maple Street', 'London', 'E1 6RF', 'sarah@example.com'),
  ('pr-minder-001', 'u-minder-001', 'James',  'Carter',   '8 Oak Avenue',    'London', 'E2 7JT', 'james@example.com'),
  ('pr-minder-002', 'u-minder-002', 'Olivia', 'Bennett',  '21 Birch Road',   'London', 'E3 4AB', 'olivia@example.com'),
  ('pr-support-001','u-support-001','Emma',   'Clarke',   NULL,              'London', NULL,     'emma@example.com');

  -- ─── Additional Support Staff ────────────────────────────────
  INSERT INTO USER (userID, username, passwordHash, phoneNumber) VALUES
    ('u-support-002', 'david_s', 'happytails-fixed-salt:b9d4820593b7d18f366c8f50478d3610bdd0f2cd70913c4a928a087892adce30b0ac6518780ba134c0eadefaf88b90579d2a85ef30d99ff58487a975ac01cc8b', '07700900005');

  INSERT INTO USER_PROFILE (profileID, userID, firstName, lastName, address, city, postcode, email) VALUES
    ('pr-support-002', 'u-support-002', 'David', 'Miller', NULL, 'London', NULL, 'david@example.com');

  INSERT INTO CUSTOMER_SUPPORT (employeeID, userID, role) VALUES
    ('emp-002', 'u-support-002', 'Support');

-- ─── Role Tables ─────────────────────────────────────────────
INSERT INTO PET_OWNER (ownerID, userID) VALUES
  ('own-001', 'u-owner-001');

INSERT INTO PET_MINDER (sitterID, userID, bio, experienceYears, ratingAvg, overallRating, medicationQualified, serviceAreaPostcode) VALUES
  ('sit-001', 'u-minder-001',
   'Experienced dog walker and boarder. I have cared for over 50 dogs and hold a pet first-aid certificate.',
   4, 4.80, 4.80, TRUE, 'E2'),
  ('sit-002', 'u-minder-002',
   'Calm and reliable minder with experience in cat care, puppy routines, and administering oral medication.',
   6, 4.90, 4.90, TRUE, 'E3');

INSERT INTO CUSTOMER_SUPPORT (employeeID, userID, role) VALUES
  ('emp-admin', 'u-admin-001',  'Support'),
  ('emp-001',   'u-support-001','Support');

-- ─── Identity Verification ───────────────────────────────────
INSERT INTO IDENTITY_VERIFICATION (verificationID, userID, documentURL, status, outcome, submittedAt, resolvedAt) VALUES
  ('iv-001', 'u-minder-001',  'https://example.com/docs/james-id.pdf', 'UnderReview', 'Pending',  '2026-05-01 09:30:00', NULL),
  ('iv-002', 'u-owner-001',   'https://example.com/docs/sarah-id.pdf', 'Pending',     'Pending',  '2026-05-03 14:15:00', NULL),
  ('iv-003', 'u-support-001', 'https://example.com/docs/emma-id.pdf',  'Verified',    'Approved', '2026-04-20 11:00:00', '2026-04-21 16:45:00');

-- ─── Pet Profile ─────────────────────────────────────────────
INSERT INTO PET_PROFILE (petID, ownerID, name, species, breed, age, weight, neutered, routines) VALUES
  ('pet-001', 'own-001', 'Buddy', 'Dog', 'Golden Retriever', 3, 28.50, TRUE,
   'Morning walk at 8am. Dinner at 6pm. Loves fetch. Nervous around large dogs — keep on lead.');

-- ─── Service Types ───────────────────────────────────────────
INSERT INTO SERVICE_TYPE (serviceTypeID, name, description, basePrice, rateCode, duration, supportedPetTypes) VALUES
  ('st-walk',    'Pet Walking',  '30-minute local walk, solo or small group.',       15.00, 'WALK_30',     30,   'Dog'),
  ('st-board',   'Pet Boarding', 'Overnight stay at the minder\'s home.',            45.00, 'BOARD_NIGHT', 1440, 'Dog,Cat'),
  ('st-daycare', 'Pet Daycare',  'Full day of play and care at the minder\'s home.', 30.00, 'DAYCARE_DAY', 480,  'Dog');

-- ─── Minder Services ─────────────────────────────────────────
INSERT INTO MINDER_SERVICE (minderServiceID, sitterID, serviceTypeID, customPrice, isActive) VALUES
  ('ms-001', 'sit-001', 'st-walk',    18.00, TRUE),
  ('ms-002', 'sit-001', 'st-board',   50.00, TRUE),
  ('ms-003', 'sit-002', 'st-walk',    20.00, TRUE),
  ('ms-004', 'sit-002', 'st-daycare', 34.00, TRUE);

-- ─── Calendars & Slots ───────────────────────────────────────
INSERT INTO CALENDAR (calendarID, sitterID, timeZone) VALUES
  ('cal-001', 'sit-001', 'Europe/London'),
  ('cal-002', 'sit-002', 'Europe/London');

-- slot-001: booked (used by bk-001 completed booking)
-- slot-002: booked (used by bk-002 pending booking)
-- slot-003: booked (used by bk-003 confirmed booking)
-- slot-004/005: free  (sit-002 availability)
-- slot-006/007: free  (additional sit-001 availability)
-- slot-008/009: free  (additional sit-002 availability)
INSERT INTO SLOT (slotID, calendarID, startTime, endTime, isBooked) VALUES
  ('slot-001', 'cal-001', '2026-05-10 09:00:00', '2026-05-10 10:00:00', TRUE),
  ('slot-002', 'cal-001', '2026-05-12 09:00:00', '2026-05-12 10:00:00', TRUE),
  ('slot-003', 'cal-001', '2026-05-15 14:00:00', '2026-05-15 15:00:00', TRUE),
  ('slot-004', 'cal-002', '2026-05-16 10:00:00', '2026-05-16 11:00:00', FALSE),
  ('slot-005', 'cal-002', '2026-05-18 15:00:00', '2026-05-18 16:00:00', FALSE),
  ('slot-006', 'cal-001', '2026-05-19 09:00:00', '2026-05-19 10:00:00', FALSE),
  ('slot-007', 'cal-001', '2026-05-21 14:00:00', '2026-05-21 15:00:00', FALSE),
  ('slot-008', 'cal-002', '2026-05-20 10:00:00', '2026-05-20 11:00:00', FALSE),
  ('slot-009', 'cal-002', '2026-05-22 15:00:00', '2026-05-22 16:00:00', FALSE);

-- ─── Location ────────────────────────────────────────────────
INSERT INTO LOCATION (locationID, postcode, street, city, county, country) VALUES
  ('loc-001', 'E1 6RF', '12 Maple Street', 'London', 'Greater London', 'UK');

-- ─── Bookings ────────────────────────────────────────────────
-- bk-001: completed — used for payment, visit report, review, messages, incident
-- bk-002: pending  — for testing accept / reject / cancel
INSERT INTO BOOKING (bookingID, bookingGroupID, ownerID, sitterID, petID, slotID, serviceTypeID, locationID,
              status, startTime, endTime, totalCost, ownerNotes) VALUES
  ('bk-001', 'bg-001', 'own-001', 'sit-001', 'pet-001', 'slot-001', 'st-walk', 'loc-001',
  'completed', '2026-05-10 09:00:00', '2026-05-10 10:00:00', 18.00,
  'Please keep Buddy on the lead at all times. He is friendly but nervous around big dogs.'),
  ('bk-002', 'bg-002', 'own-001', 'sit-001', 'pet-001', 'slot-002', 'st-walk', 'loc-001',
  'pending',    '2026-05-12 09:00:00', '2026-05-12 10:00:00', 18.00, NULL);

-- bk-003: confirmed — Sarah with James
-- bk-004: cancelled  — Sarah with Olivia
INSERT INTO BOOKING (
  bookingID, bookingGroupID, ownerID, sitterID, petID, slotID, serviceTypeID, locationID,
  status, startTime, endTime, selectedTime, totalCost, ownerNotes, cancellationReason
) VALUES
  ('bk-003', 'bg-003', 'own-001', 'sit-001', 'pet-001', 'slot-003', 'st-walk', 'loc-001',
   'confirmed', '2026-05-15 14:00:00', '2026-05-15 15:00:00', NULL, 18.00,
   'Please keep Buddy on the lead at all times. He is friendly but nervous around big dogs.', NULL),
  ('bk-004', 'bg-004', 'own-001', 'sit-002', 'pet-001', 'slot-005', 'st-walk', 'loc-001',
   'cancelled', '2026-05-18 15:00:00', '2026-05-18 16:00:00', NULL, 20.00,
   'Booking was cancelled after confirmation.', 'Owner cancelled before the session.');

-- ─── Payment ─────────────────────────────────────────────────
INSERT INTO PAYMENT (paymentID, bookingID, serviceCost, platformFee, amount,
                     paymentMethod, paymentStatus, escrowStatus) VALUES
  ('pay-001', 'bk-001', 18.00, 0.90, 18.90, 'card', 'Released', 'Released');

-- ─── Visit Report ─────────────────────────────────────────────
INSERT INTO VISIT_REPORT (reportID, bookingID, taskChecklist, behaviouralNotes, completedAt) VALUES
  ('vr-001', 'bk-001',
   'Fed: Yes | Walk completed: Yes | Medication: N/A | Water: Yes',
   'Buddy was energetic and playful throughout. No issues. He enjoyed the park.',
   '2026-05-10 10:05:00');

-- ─── Incident Report ─────────────────────────────────────────
INSERT INTO INCIDENT_REPORT (incidentID, bookingID, employeeID, reporterUserID, incidentType, severityLevel, description) VALUES
  ('inc-001', 'bk-001', 'emp-001', 'u-minder-001', 'Other', 'Low',
   'Buddy briefly slipped his collar during the walk but was recovered immediately. No injury. Owner notified.');

-- ─── Review ──────────────────────────────────────────────────
INSERT INTO REVIEW (reviewID, bookingID, reviewerUserID, rating, comment) VALUES
  ('rev-001', 'bk-001', 'u-owner-001', 5,
   'James was absolutely wonderful with Buddy! Very professional, caring and communicative. Will definitely book again.');

-- ─── Review Flag ─────────────────────────────────────────────
INSERT INTO REVIEW_FLAG (flagID, reviewID, flaggerUserID, reason, status) VALUES
  ('rf-001', 'rev-001', 'u-minder-001', 'Testing the flag workflow — not a real dispute.', 'Open');

-- ─── Conversation & Messages ─────────────────────────────────
INSERT INTO CONVERSATION (conversationID, bookingID) VALUES
  ('conv-001', 'bk-001');

INSERT INTO MESSAGE (messageID, conversationID, senderUserID, receiverUserID, content) VALUES
  ('msg-001', 'conv-001', 'u-owner-001',  'u-minder-001',
   'Hi James! Just a reminder that Buddy gets nervous around big dogs. Please keep him on the lead.'),
  ('msg-002', 'conv-001', 'u-minder-001', 'u-owner-001',
   'Of course Sarah, I will keep Buddy safe and comfortable the whole time. Will send an update after!'),
  ('msg-003', 'conv-001', 'u-minder-001', 'u-owner-001',
   'Walk done! Buddy was a star. He loved sniffing around the park. All good here.');

-- ─── Dispute ─────────────────────────────────────────────────
INSERT INTO DISPUTE (disputeID, bookingID, userID, employeeID, disputeType, reason,
                     status, isRefundRequested, resolutionNotes, severityLevel, assignedAt, createdAt) VALUES
  ('disp-001', 'bk-001', 'u-owner-001', 'emp-001', 'ServiceQuality',  'Review flag escalated to dispute for resolution.',        'Open',     FALSE, NULL,                                    'Medium', NOW(), NOW()),
  ('disp-002', 'bk-001', 'u-owner-001', NULL,      'RefundRequest',   'Service quality concerns regarding pet care standards.',  'Open',     TRUE,  NULL,                                    'High',   NULL,  NOW()),
  ('disp-003', 'bk-002', 'u-owner-001', NULL,      'PaymentDispute',  'Payment discrepancy for daycare service.',                'Pending',  TRUE,  NULL,                                    'Medium', NULL,  NOW()),
  ('disp-004', 'bk-002', 'u-owner-001', 'emp-001', 'NoShowComplaint', 'Scheduling conflict and cancellation policy dispute.',    'Resolved', FALSE, 'Issue resolved by support after case review.', 'Low', NOW(), NOW());

-- =============================================================
-- SCHEMA MIGRATION — run once against an existing database
-- =============================================================

-- Add persistent email template storage to PLATFORM_SETTINGS
ALTER TABLE PLATFORM_SETTINGS
  ADD COLUMN emailTemplatesJson TEXT NULL
  COMMENT 'JSON object keyed by template name storing subject and body for each automated email';

-- ─── Notifications (pet owner u-owner-001 / Sarah Thompson) ──────────────
INSERT IGNORE INTO NOTIFICATION (notificationID, recipientID, channel, title, body, isRead, sentAt) VALUES
  ('notif-o-001', 'u-owner-001', 'push',
   'Booking Confirmed',
   'Olivia Bennett accepted your Dog Walking booking for 16 May.',
   FALSE, '2026-04-10 09:15:00'),

  ('notif-o-002', 'u-owner-001', 'push',
   'Message from Olivia',
   'Olivia sent you a message: "Hi! Just confirming I''ll be there at 10am tomorrow."',
   FALSE, '2026-04-10 10:30:00'),

  ('notif-o-003', 'u-owner-001', 'push',
   'Visit Complete',
   'Olivia has submitted a visit report for your pet. Everything went smoothly!',
   TRUE,  '2026-04-09 12:00:00'),

  ('notif-o-004', 'u-owner-001', 'push',
   'Leave a Review',
   'How was your experience with Olivia? Tap to leave a review.',
   TRUE,  '2026-04-08 17:00:00'),

  ('notif-o-005', 'u-owner-001', 'push',
   'Booking Cancelled',
   'Your Dog Daycare booking for 18 May has been cancelled.',
   TRUE,  '2026-04-07 08:45:00');

-- ─── Notifications (pet minder u-minder-002 / Olivia Bennett) ────────────
INSERT IGNORE INTO NOTIFICATION (notificationID, recipientID, channel, title, body, isRead, sentAt) VALUES
  ('notif-m-001', 'u-minder-002', 'push',
   'New Booking Request',
   'You have a new Dog Walking request for 16 May at 10:00 AM. Tap to review.',
   FALSE, '2026-04-10 08:50:00'),

  ('notif-m-002', 'u-minder-002', 'push',
   'Booking Cancelled',
   'A Dog Daycare booking for 18 May has been cancelled by the owner.',
   FALSE, '2026-04-09 14:20:00'),

  ('notif-m-003', 'u-minder-002', 'push',
   'Payment Released',
   'Payment of £34.00 for the Dog Daycare session on 5 Apr has been released to you.',
   TRUE,  '2026-04-06 10:00:00'),

  ('notif-m-004', 'u-minder-002', 'push',
   'New Review Received',
   'A pet owner left you a 5-star review: "Olivia was fantastic with our dog!"',
   TRUE,  '2026-04-05 18:30:00'),

  ('notif-m-005', 'u-minder-002', 'push',
   'Reminder: Upcoming Booking',
   'You have a Dog Walking booking tomorrow at 10:00 AM. Don''t forget to check in!',
   TRUE,  '2026-04-04 09:00:00');

SET FOREIGN_KEY_CHECKS = 1;