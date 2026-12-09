# Teen Service Project (`andersoneverett/tsp`)

> Expanding access to paid service years for youth through research, advocacy, and local action.

This repository hosts both of Teen Service Project’s two focused pillars:

1. **Public Website & Policy Hub (`docs/` → `teenserviceproject.org`)**: Multi-page static HTML/CSS site configured for **GitHub Pages** (`main` → `/docs`), featuring our neo-brutalist visual system (`#4AA1F2` / `#0F172A` / `#F4F1EA`), quantitative policy research hub (`docs/research/`), legal policies (`privacy.html`, `terms.html`), and our single **Action Network** signup list.
2. **Service-to-Career Tooling (`lib/` → `app.teenserviceproject.org`)**: A youth-first **Flutter (Material 3) + Firebase** web application for ages 16–24 across *High School Service-Learning*, *Bridge / Gap Year*, *Paid Service Year / AmeriCorps*, and *Independent Community Project* tracks.

---

## Part 1: GitHub Pages Static Website (`docs/`)

```text
docs/
├── CNAME                   # Custom domain: teenserviceproject.org
├── index.html              # Home page (Mission, Demands, Benchmarks, Two Pillars, FAQ, Action Network #join)
├── privacy.html            # Plain-English Privacy Policy (website + app.teenserviceproject.org)
├── terms.html              # Plain-English Terms of Use (website + app.teenserviceproject.org)
├── research/
│   └── index.html          # Quantitative Policy Research & Briefs Hub + Action Network signup
└── assets/
    ├── css/site.css        # Neo-brutalist stylesheet + Action Network form overrides
    └── images/             # favicon.png, apple-touch-icon.png, share.jpg
```

---

## Part 2: `tsp_platform` 3-Stage Youth Workflow (`lib/`)

1. **Stage 1 — Scope & Ideate (`lib/features/projects/`)**: Define the community need, set measurable milestones, and apply embedded **Asset Mapping** and **Design Thinking** Concept Cards directly on the `ServiceProject` document.
2. **Stage 2 — Log & Reflect (`lib/features/checkins/`)**: Record lightweight **Milestone Check-Ins** (hours logged + **Stakeholder Listening** insights + **Impact Reflection** notes + optional media uploads).
3. **Stage 3 — Career & College Artifacts (`lib/features/artifacts/` & `lib/features/copilot/`)**: Synthesize logged scope, Concept Card notes, and check-ins into action-verb **Resume Bullets**, **Common App (150-char) + College Essay Drafts**, and **Verified Civic Portfolio** exports powered by `gemini-4-hydrogen` via Firebase AI Logic (with Demo Mode fallback).

### Shared-Device Privacy Safeguard
Firestore web offline persistence defaults to **OFF** (`Settings(persistenceEnabled: false)`) so students on school or library Chromebooks do not retain cached reflections locally. Users on personal devices can opt in from the sign-in screen or Profile & Security drawer.

### Owner-Only Firestore Collections (`firestore.rules`)
- `users/{userId}` — individual youth profile & track goals (`request.auth.uid == userId`)
- `projects/{projectId}` — self-scoped `ServiceProject` with embedded `conceptResponses` (`resource.data.userId == request.auth.uid`)
- `checkins/{checkinId}` — timestamped `MilestoneCheckIn` entries (`resource.data.userId == request.auth.uid`)
- `artifacts/{artifactId}` — generated `CareerArtifactDraft` records (`resource.data.userId == request.auth.uid`)

### Run & Verify Locally
```bash
flutter pub get
flutter analyze
flutter test
flutter build web --release
flutter run -d chrome
```
