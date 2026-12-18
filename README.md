# BEYOND | بيوند

**Why stop? Go beyond.** A bilingual, mobile-first Al Dhafra discovery and community platform prototype.

This package is an upgrade of the supplied BEYOND source project. It preserves the existing React application, role workspaces, local demo workflows and Supabase schema while refining the product hierarchy, mobile navigation, passport entry point, business discovery and visual system.

## Run locally

Requirements: Node.js 20+ and npm.

```bash
npm install
npm run dev
```

Open the local URL printed by Vite. To create a production build:

```bash
npm run build
npm run preview
```

The application runs in **local interactive demo mode** without an account, API key, AI credit or paid service. Demo state is saved in the browser's `localStorage` under `beyond-demo-v2`. Use Profile → Reset demo data on this device to reset it.

## What works in this prototype

- English / Arabic interface toggle, RTL layout and responsive mobile/desktop layout.
- Visitor home led by the passport summary, local business categories and youth participation; region discovery remains available as a secondary journey. Search, category filters, saved places and external map directions.
- Local business directory with six fictional demo listings across food, crafts, workshops, fashion, experiences and wellness. Profiles show offerings; none are represented as confirmed Liwa Festival vendors.
- Youth opportunity board, expression-of-interest flow, draft creation and visible safeguarding requirements. This is not a live recruitment system.
- Digital passport with an empty first-visit account, a separate showcase mode with sample history, faint locked stamps, collected stamp memories and clickable story details.
- Visitor code, staff stamp desk and duplicate-stamp protection in the local demo state. This simulates an in-person verification flow; it is not secure production QR issuance.
- Business dashboard, offerings, private feedback view and admin review queue. Feedback is gated behind a collected passport stamp in the demo.
- Bilingual, curated guide with local rule-based responses and source links. It is not an LLM and does not invent live opening hours, ticket availability or directions.
- Persistent demo data and reset control.

## Important production boundaries

This build is an interactive prototype, not a deployed multi-user service. Local demo data is device/browser-specific and is not shared between visitors, staff, businesses or admins. A real release requires:

1. A Supabase project, reviewed migration and environment variables. Start with a staging project; do not point this at the original BEYOND database without a verified backup and migration plan.
2. Supabase Auth, verified role approvals, secure server-side stamp-token creation/redemption, rate limits and audit logging. The included `supabase/schema.sql` is a foundation and must be reviewed and tested in staging before production use.
3. A real business-verification process, trusted destination coordinates, approved vendor records, accurate menus/prices/hours and image rights.
4. Real youth programme rules, age/eligibility checks, guardian consent process where required, named adult supervisors, staff training and escalation contacts. The prototype deliberately avoids direct adult-to-minor messaging.
5. Native-speaker review of all Arabic copy, especially legal, safety, heritage and programme wording.
6. Real AI guide integration only after choosing a provider, adding server-side secrets and grounding answers in approved content. Do not expose service-role keys in browser code.
7. Accessibility, browser/device testing, security review, backup/restore testing, privacy notice, terms and a production incident process.

## Data and editorial policy

- Region facts and destination descriptions are kept separate from illustrative demo business listings and opportunities.
- No invented vendor partnership, event participation, prices, schedules, visitor numbers or availability are represented as confirmed facts.
- External directions open Google Maps search; BEYOND does not provide turn-by-turn navigation.
- Location is not continuously tracked. The prototype does not request location permission.
- Feedback is anonymous by default and the optional contact control is deliberately non-functional in demo mode.
- The guide uses a small set of curated rules and official links. It should not be described as an AI-powered live assistant until connected to a grounded backend.

## Official research links used for the region content

- Experience Abu Dhabi, [Al Dhafra](https://visitabudhabi.ae/en/where-to-go/regions/al-dhafra)
- Abu Dhabi Culture, [Liwa Oasis](https://abudhabiculture.ae/en/Cultural-Heritage/Tangible/Cultural-Landscapes-And-Oases/Liwa-Oasis)
- Experience Abu Dhabi, [Tel Moreeb](https://visitabudhabi.ae/en/things-to-do/nature-and-wildlife/natural-wonders/tel-moreeb)
- Experience Abu Dhabi, [Dalma Island](https://visitabudhabi.ae/where-to-go/islands/dalma-island)
- Experience Abu Dhabi, [Sir Bani Yas Island](https://visitabudhabi.ae/en/where-to-go/islands/sir-bani-yas-island/)
- Experience Abu Dhabi, [Al Mirfa](https://visitabudhabi.ae/en/where-to-go/marinas-waterfronts/al-mirfa)
- Experience Abu Dhabi, [Liwa International Festival](https://visitabudhabi.ae/en/events/liwa-international-festival)
- Abu Dhabi Media Office, [Liwa International Festival 2027 announcement](https://www.mediaoffice.abudhabi/en/arts-culture/under-the-patronage-of-hamdan-bin-zayed-liwa-international-festival-2027-liwa-2027-to-take-place-in-al-dhafra-region/)
- Official Liwa Festival, [Plan your visit](https://liwainternationalfestival.ae/en/plan-your-visit)
- Abu Dhabi Government, [About Abu Dhabi](https://www.abudhabi.gov.ae/en/about-abu-dhabi/)

Festival dates and schedules are time-sensitive. Confirm them against official channels before displaying them as current.

## Validation note

The source files were checked for TypeScript/JSX transpilation syntax and CSS brace balance. A full `npm run build` was not completed in the packaging environment because the npm registry could not be reached to install dependencies (`EAI_AGAIN`). Run `npm install` and `npm run build` in Bolt or another connected Node environment before presenting this as a verified build.

## Project structure

```text
src/
  App.tsx       Main role-aware interactive application and workflows
  data.ts       Typed editorial content and explicitly illustrative demo data
  main.tsx      React entry point
  styles.css    Responsive visual system and RTL support
supabase/
  schema.sql    Auth, roles, destinations, businesses, offerings, stamps,
                opportunities, feedback, audit tables and starter RLS policies
```

## Visual direction

Warm paper, heritage burgundy, muted palm green and soft gold. The interface uses a mobile bottom navigation, a floating guide entry point, compact passport summary, tactile category tiles, subtle transitions and responsive layouts. The passport keeps varied ink stamps rather than a uniform dashboard grid. The original uploaded reference photos were used as design guidance only; no personal photos are embedded in this package.
