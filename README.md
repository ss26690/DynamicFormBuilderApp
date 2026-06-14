# Dynamic Form Builder

iOS app that renders a form from a JSON file. Field types, validation rules, theme colours, and conditions all come from the JSON — the SwiftUI views just display what the JSON describes.

Built as an Eulerity take-home. Minimum deployment target: **iOS 16**.

## Screenshots

| Loaded form | Validation errors | Save success |
|-------------|-------------------|--------------|
| ![Form loaded](docs/screenshots/01-form-loaded.png) | ![Validation errors](docs/screenshots/02-validation-errors.png) | ![Save success](docs/screenshots/03-save-success-alert.png) |

---

## What you need

- macOS with **Xcode 15+** (tested on Xcode 26.x)
- An iPhone simulator (e.g. iPhone 17)

No third-party packages. Everything is plain Swift + SwiftUI.

---

## Open and run the app

1. Clone or download this repo.
2. Open `DynamicFormBuilderApp.xcodeproj` in Xcode.
3. Pick a simulator from the device menu (top toolbar).
4. Press **Cmd + R** to build and run.

The app reads `DynamicFormBuilderApp/Resources/form.json` on launch and draws the form from that file.

---

## Change the form JSON

The live form is controlled by one file:

```
DynamicFormBuilderApp/Resources/form.json
```

**Steps:**

1. Edit `form.json` (or replace it entirely with a new payload).
2. **Cmd + B** to rebuild — Xcode copies the file into the app bundle on build.
3. **Cmd + R** to run again.

You do not need to touch Swift code for normal JSON changes (new fields, labels, colours, validation flags, etc.).

### Supported field types

| JSON `type`   | What it renders                          |
|---------------|------------------------------------------|
| `TEXT`        | Text field (PLAIN, NUMBER, URI, etc.)    |
| `DROPDOWN`    | Single or multi-select menu              |
| `TOGGLE`      | On/off switch                            |
| `CHECKBOX`    | Multi-option list, or single legal consent |
| Anything else | Silently skipped (no crash)              |

### Theme keys

```json
"theme": {
  "background_color": "#FFFFFF",
  "text_color": "#111827",
  "border_color": "#D1D5DB",
  "error_color": "#B91C1C",
  "accent_color": "#2563EB"
}
```

`accent_color` is optional. If you leave it out, the app uses `#2563EB`.

---

## Run tests

### From Xcode

Press **Cmd + U** to run all tests (33 at the time of writing).

To run only the full-flow integration tests:

1. Open the Test navigator (Cmd + 6).
2. Expand `DynamicFormBuilderAppTests` → `FormFlowIntegrationTests`.
3. Click the diamond next to any test, or run the whole group.

### From Terminal

```bash
cd "/path/to/DynamicFormBuilderApp"

xcodebuild test \
  -scheme DynamicFormBuilderApp \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2'
```

Replace the simulator name if yours is different (`xcrun simctl list devices available`).

---

## Test layout

```
DynamicFormBuilderAppTests/
├── Unit/              # Parsing, validation, ViewModel, repository
├── Integration/       # End-to-end flow tests
├── Fixtures/          # Sample JSON files for tests
└── Mocks/             # Mock repository / data provider
```

### Fixture files (for automated tests)

| File                    | Purpose                                      |
|-------------------------|----------------------------------------------|
| `campaignSetup.json`    | Standard campaign form (matches sample JSON) |
| `basePayload.json`      | Simple form, empty billing dropdown          |
| `allInOnePayload.json`  | Edge cases: unknown type, dark theme, etc.   |

These live in the **test bundle**, separate from `Resources/form.json`.

---

## Integration flow tests (test multiple JSONs)

File: `DynamicFormBuilderAppTests/Integration/FormFlowIntegrationTests.swift`

Each test runs the same steps the user goes through in the app:

1. Load form  
2. Tap Save on empty form → should fail if required fields exist  
3. Fill fields with sample values  
4. Tap Save again → pass or fail depending on the JSON  
5. If save passed → reset (same as tapping OK on the success alert) → fields should be empty  

### Test the JSON currently in the app

After you update `Resources/form.json`:

1. Rebuild (**Cmd + B**).
2. Run `test_flow_appBundleFormJSON`.

This loads the real bundle file — no code changes needed.

### Add a new JSON for automated testing

1. Drop your file in `DynamicFormBuilderAppTests/Fixtures/`, e.g. `myForm.json`.
2. Open `FormFlowHarness.swift` and add an entry to `FormFlowRegistry.scenarios`:

```swift
FormFlowScenario(
    fixtureName: "myForm",           // filename without .json
    expectedTitle: "My Form Title",  // form_title from JSON
    expectedRenderableFieldCount: 3, // known fields only (unknown types don't count)
    expectsSubmitSuccessAfterFill: true,
    notes: "Short note for yourself"
)
```

3. Run tests. Optionally add a dedicated test method in `FormFlowIntegrationTests.swift`:

```swift
func test_flow_myForm() async throws {
    let scenario = FormFlowRegistry.scenarios.first { $0.fixtureName == "myForm" }!
    try await FormFlowHarness.runFullFlow(scenario: scenario)
}
```

Set `expectsSubmitSuccessAfterFill` to `false` if the form cannot pass validation even when filled (e.g. a required dropdown with `"options": []`).

---

## Project structure

```
DynamicFormBuilderApp/
├── App/                    # @main entry, wires DI container
├── Core/
│   ├── DI/                 # AppContainer
│   ├── Errors/
│   └── Extensions/
├── Data/
│   ├── DTOs/               # JSON decoding (AnyFieldDTO polymorphic parser)
│   ├── Providers/          # Loads raw JSON bytes
│   └── Repositories/       # DTO → domain mapping
├── Domain/
│   ├── Models/
│   ├── Validation/         # RequiredRule, MaxLengthRule, etc.
│   └── Conditions/         # Show/hide fields based on other field values
├── Presentation/
│   ├── Theme/
│   ├── ViewModels/         # FormViewModel (ObservableObject)
│   ├── Factory/            # Picks the right field view per type
│   └── Views/
└── Resources/
    └── form.json           # ← form the app loads at runtime
```

Data flow in short:

```
form.json → LocalJSONFormDataProvider → LocalFormRepository → FormDefinition
                                                                      ↓
                                                              FormViewModel
                                                                      ↓
                                                              FormView + field views
```

Dependencies are injected through `AppContainer`. No singletons.

---

## App behaviour worth knowing

- **Validation** — errors show after you touch a field, or after the first Save attempt.
- **Save** — validates everything. On success, an alert appears. Tapping **OK** clears all fields.
- **Unknown field types** (e.g. `COLOR_PICKER`) — decoded safely, not shown, app keeps running.
- **Empty dropdown options** — field renders as disabled with “No options available”.
- **Conditions** — fields can show/hide based on another field’s value (see `allInOnePayload.json` for an example).

---

## Screenshots (reference)

Screenshots live in `docs/screenshots/`. They are linked at the top of this README.

| File | When to take it |
|------|-----------------|
| `01-form-loaded.png` | App just opened, form visible with your JSON |
| `02-validation-errors.png` | Tap Save without filling required fields — red borders / error text |
| `03-save-success-alert.png` | Fill form correctly, tap Save, “Saved” alert showing |

### How to take them (simulator)

1. Run the app in the simulator.
2. **Cmd + S** saves the simulator window to Desktop,  
   **or** **File → Save Screen** in the Simulator menu.
3. Rename and move the file into `docs/screenshots/`.

If images do not show on GitHub, make sure the folder is committed:

```bash
git add docs/screenshots/*.png README.md
git commit -m "Add README and screenshots"
git push
```

---

## Troubleshooting

**“Failed to load form” on launch**

- JSON syntax error — paste into [jsonlint.com](https://jsonlint.com) to check.
- Missing required top-level keys: `theme`, `form_title`, `fields`.
- Rebuild after editing `form.json` (Cmd + B).

**Tests fail after changing `form.json`**

- Run `test_flow_appBundleFormJSON` — it uses whatever is in the bundle after rebuild.
- If your new JSON cannot submit successfully (e.g. required dropdown with no options), that test still passes load but may not reach the reset step. That is expected.

**Simulator not found in xcodebuild**

List devices: `xcrun simctl list devices available`  
Use an exact name from that list in the `-destination` flag.

---

## License

Private take-home project. Adjust as needed for submission.
