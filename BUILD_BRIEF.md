# BEYOND product acceptance brief

This repository is the source of truth for the standalone BEYOND prototype. Do not replace it with a generic travel template or remove working workflows to simplify the build.

## Product thesis

Places are words that show, but don't tell. BEYOND helps visitors discover Al Dhafra through destinations, local businesses, community participation and verified in-person experiences. The passport is the memory layer connecting discovery to real-world participation.

## Product loop

Discover a place or maker → plan a visit → experience it in person → an approved staff member verifies the visit → a stamp is issued → the stamp opens its story → the visitor may leave optional anonymous feedback → businesses learn from verified feedback → visitors discover what to explore next.

## Roles

- Visitor: discover, save places, use guide, view passport, receive stamps, give feedback only after a verified stamp in production.
- Business owner: request approval, manage own business profile and offerings, view aggregate feedback without visitor identity.
- Youth participant / youth-led business: request role and business review; opportunities are supervised, age-appropriate and require guardian/supervisor steps where required.
- Staff / ambassador: approved staff can verify a visitor in person and issue eligible stamps through a secure server-side flow.
- Admin: approve roles, businesses, offerings, experiences, opportunities and stamp templates; review audit trail.

A single person may hold multiple approved roles. Never allow a client-side role selector to grant real permissions.

## Non-negotiable safeguards

- No continuous location tracking, facial recognition, visitor-to-visitor messaging or unrestricted adult-to-minor messaging.
- Guardian consent is not inferred from a checkbox. Record it only through a real approved process.
- Do not expose phone/email to business users unless a visitor explicitly opts in through a safe approved process.
- No remote stamp issuance. Short-lived signed tokens, replay protection, rate limits and server-side role checks are required in production.
- Keep demo listings, sample opportunities, sample prices and sample analytics clearly labelled. Never invent local partners or claims.

## Definition of done for the prototype

Every visible navigation item and primary action has a meaningful outcome. Forms validate required fields. Modals can close. Search and filters update results. The passport stamp memories open on tap. Role switching changes the demo workspace. Demo state survives refresh and can be reset. Arabic toggles RTL. Mobile layouts remain usable. Build/typecheck errors must be resolved before a production claim.
