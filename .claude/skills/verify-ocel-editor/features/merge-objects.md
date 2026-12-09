# Merge objects

The `Merge Objects` step replaces the selected objects with one new object. The new object is related to every event any of them was related to. The merged objects are removed. Attributes can be copied from one of the merged objects.

## Sub-features

- `merge-target`: `textbox "New object id"` and `combobox "Object type"` (existing or new type) define the new object.
- `merge-select`: `button "Objects to merge"` with `Select by` and an object search, `button "Search for an object…"`.
- `merge-copy`: `button "Copy attributes from (optional)"` picks the object whose attributes the new object takes.
- `merge-qualifier`: `textbox "Qualifier of the new event relations (optional)"`.

## How to get to it (user POV)

- Open `Ocel Editor`, choose `Add edit`, then `Merge Objects`.

## Driving it with Playwright (drive.mjs)

Preconditions:

- `doctor.sh` is all `ok`. `Container Logistics` is imported via `importDefaultOcel`.

- **Configure.** Add `Merge Objects`. Fill `textbox "New object id"` with `forklift-fleet` and type `Forklift` into `combobox "Object type"`. Use `button "Search for an object…"` to pick the three forklifts.
- **Save and prove.** Save as `cl-merged`. On `cl-merged`, Log Overview must show `13,880 of 7 object types` (3 forklifts become 1), and a new rename step must list `option "Forklift 1"`. On `Container Logistics`, Log Overview still shows `13,882 of 7 object types`.
- **Proof.** No journey yet.

## Gotchas

- Not yet proven. The forklift ids are not mapped. Read them from the object search's options during the journey and log them.
- `@ocelescope/core` 0.13.0's object picker ignores its `viewId`, and the editor's `IdPicker` works around that so the search lists objects as earlier steps leave them. A journey that merges objects added by an earlier `Add Objects` step proves the workaround. If those objects are missing from the search, report a failure.
