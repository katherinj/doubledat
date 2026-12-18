-- Preserve the closed notice. Only builds displaying the new privacy notice can enroll people.
insert into private.waitlist_notices (version, adult_text, consent_text, privacy_updated_on, accepted) values
  ('2026-12-18', 'I''m 18 or older.', 'Email me when Double Dat launches near me. I can unsubscribe anytime.',
   '2026-12-18', true);
