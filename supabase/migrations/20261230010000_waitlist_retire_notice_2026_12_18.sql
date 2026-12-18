-- Retire the December 18 notice. Release this only after the website shows the December 19 notice, which it does
-- once the change that adds this migration is merged: from then on only a stale browser tab sends 2026-12-18.
update private.waitlist_notices set accepted = false where version = '2026-12-18';
