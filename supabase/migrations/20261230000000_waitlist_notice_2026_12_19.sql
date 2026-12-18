-- The December 19 privacy notice: confirmed signups are deleted 12 months after the last request, as
-- private.purge_waitlist does, not 12 months after joining. Age and consent wording are unchanged.
-- Both versions accept signups until the website shows the new notice; a later migration retires 2026-12-18.
insert into private.waitlist_notices (version, adult_text, consent_text, privacy_updated_on, accepted) values
  ('2026-12-19', 'I''m 18 or older.', 'Email me when Double Dat launches near me. I can unsubscribe anytime.',
   '2026-12-19', true);
