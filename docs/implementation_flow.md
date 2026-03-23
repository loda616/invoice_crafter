Invoice Crafter Implementation Flow (Phases 1-7)

Overview
- Translate the high-level plan in invoice_crafter_implementation_plan.md into an actionable flow suitable for execution.
- This document provides phase-by-phase tasks, dependencies, acceptance criteria, and suggested PR/branching guidance.

Guiding principles
- Work in phases with gates: Phase 1 must stabilize RTL, editor flow, and basic validation before Phase 2.
- Many Phase 2 items can run in parallel with Phase 1, but some depend on Phase 1 completion.
- Use one focused PR per phase when possible; roll up smaller tasks under the phase umbrella.
- Maintain RTL and Arabic-first UX as ongoing cross-cutting concerns.

Phases at a glance
- Phase 1: Critical Bug Fixes (2 days)
- Phase 2: Code Quality Fixes (2–3 days)
- Phase 3: Architecture Improvements (4–5 days)
- Phase 4: UI/UX Improvements (5–7 days)
- Phase 5: High Priority Features (8–10 days)
- Phase 6: Medium Priority Features (7–10 days)
- Phase 7: Testing (3–4 days)

Phase 1 — Critical Bug Fixes (Phase 1 should be completed first)
Objectives
- RTL/global locale wired in MaterialApp
- didChangeDependencies guard to avoid losing invoice edits
- Save flow shows success only after a real save; provide error handling
- Basic form validation scaffolding (Form + TextFormField)
- PDF logo rendering: real logo if provided, gray placeholder if not

Key tasks and acceptance criteria
1) CI-1 Global RTL Direction in MaterialApp
- Implement locale: ar and RTL delegates (GlobalMaterialLocalizations, GlobalWidgetsLocalizations, GlobalCupertinoLocalizations)
- Acceptance: App renders RTL UI on Arabic devices; locale is fixed to Arabic by default in app entry point

2) CI-2 didChangeDependencies guard in editor
- Guard to initialize once using a boolean flag; avoid context-read in initState
- Acceptance: Fills _currentInvoice once without reinitializing on keyboard/show keyboard

3) CI-3 Save flow validation
- Save uses result of repository call; show success/failure snackbar
- Acceptance: On success, snackbar shows success text; on failure, red snackbar or error state

4) CI-4 Basic form validation scaffolding
- Wrap main invoice form in a Form with a GlobalKey
- Convert at least the main fields to TextFormField with validators
- Expose validate() method for parent
- Acceptance: Parent can call form.validate() and proceed only if true

5) CI-5 PDF logo rendering
- PDF header uses logo if available; otherwise show initials placeholder
- Import changes to read file bytes when logo exists
- Acceptance: PDF header shows company logo when path provided; otherwise initials box

Phase 2 — Code Quality Fixes
Objectives
- Add error handling around DB init and CRUD
- Replace hardcoded colors with theme colors in UI and PDFs
- Replace print with debugPrint in settings/provider code
- Defensive model parsing and import cleanup
- Update .gitignore accordingly

Key tasks and acceptance criteria
- CQI-1 DB error handling wrappers and safe init
- CQI-2 Theme-aware colors in invoice_preview.dart and pdf_service.dart
- CQI-3 Replace prints with debugPrint in settings_provider.dart
- CQI-4 Defensive parsing helpers in Invoice.fromJson and related factories
- CQI-7 Update .gitignore for generated files

Phase 3 — Architecture Improvements
Objectives
- Split large InvoiceForm into smaller widgets and introduce a controller
- Wire up dead widgets in invoice_list/home screens
- Introduce PdfProvider to isolate PDF logic
- Create InvoiceCalculator utility

Key tasks and acceptance criteria
- AI-1 Create 4-5 small widgets and a controller; InvoiceForm refactors show reduced code size in main form
- AI-2 Wire EnhancedInvoiceCard/ModernDashboard into existing flows
- AI-3 PdfProvider with minimal public API to generate PDFs and share
- AI-4 InvoiceCalculator with subtotal/tax/discount/total helpers

Phase 4 — UI/UX Improvements
Objectives
- RTL/icons alignment, Arabic fonts, PDF RTL totals, empty states, unsaved changes guard, swipe-to-delete, hijri option placeholder

Key tasks and acceptance criteria
- UX-1 Arrow icons swapped in RTL patterns
- UX-2 Cairo/Amiri font integration (pubspec + theme)
- UX-3 PDF totals aligned to RTL; correct alignment in header/footer
- UX-4 Empty state visuals for empty invoice lists
- UX-6 Unsaved changes confirmation scaffold
- UX-7 Swipe-to-delete with Undo scaffold
- UX-8 Hijri date picker integration (plan sketch; defer heavy work to later)

Phase 5 — High Priority Features
Objectives
- Client management module skeleton; multiple new files; navigation item
- PDF template system scaffolding; selectable templates
- Invoice status workflow hooks and ZATCA QR scaffolding

Key tasks and acceptance criteria
- HP-1 Client module scaffold; integration points with InvoiceEditor
- HP-2 PDF templates architecture and base interface
- HP-3 Invoice status copyWith and status transitions wiring
- HP-4 ZATCA helper skeleton and footer integration

Phase 6 — Medium Priority Features
Objectives
- Recurring invoices; multi-currency support; export; sharing; business profile enhancements

Key tasks and acceptance criteria
- MP-1 Recurring invoice model/repo and screens
- MP-2 Currency enum + picker in invoice form
- MP-3 Export to CSV/Excel service
- MP-4 Share flow improvements (WhatsApp/URL launcher)
- MP-5 Logo picker and bank detail fields; persistence via SettingsProvider

Phase 7 — Testing
Objectives
- Unit tests for model/calculator; widget tests for invoice form; provider tests; e2e-ish tests for flows

Key tasks and acceptance criteria
- CRUD flows exercised via tests; ZATCA helper tests; invoice calculator tests
- CI runs all tests and passes; coverage reported

Branching and PR workflow (suggested)
- Phase 1: feature/phase1-fixes
- Phase 2: feature/phase2-code-quality
- Phase 3: feature/phase3-architecture
- Phase 4: feature/phase4-uiux
- Phase 5: feature/phase5-hp
- Phase 6: feature/phase6-mp
- Phase 7: phase7-testing

Validation plan
- Phase gates require all critical phase acceptance criteria before moving forward
- Lightweight smoke tests run after each phase; more exhaustive tests in Phase 7

Notes
- This flow aligns with the plan in invoice_crafter_implementation_plan.md and adds concrete execution flow and acceptance criteria to drive implementation.
