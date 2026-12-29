# Mo'eentech — المراقبة الصحية

App built to match the mainntak Arabic patient/doctor experience.

## Structure

```
MoeenTech/
├── apps/
│   ├── physician/    # Flutter app (Arabic RTL — like the screen recording)
│   └── platform/     # Separate Next.js analytics (admins only)
```

## Flutter App (`apps/physician`)

Doctor-only clinical assessment app (English + Arabic):

- Splash → Onboarding → Doctor login
- Tabs: **Check** · **Results** · **Records** (no appointments)
- Enter patient info → 4-image capture → pain → symptoms → submit
- Risk results & case history for the physician

No patient role. No analytics in the mobile app.

```bash
cd apps/physician
flutter pub get
flutter run -d chrome --web-port=8080
```

## Platform (separate)

```bash
npm run dev:platform
# → http://localhost:3001
```
# Mo-eentech-Platform
