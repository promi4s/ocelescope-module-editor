# Rename object types and activities

The `Rename Object Type` and `Rename Activity` steps give the selected objects or events a new type. A fixed name merges several types into one. Naming by an attribute value splits a type by that attribute. The edit applies to a saved copy, never to the source OCEL.

## Sub-features

- `rename-select`: pick the types in `button "Objects to rename"` (or `"Events to rename"`). The list has `Select all`, `Invert selection`, `Select none`, and a `0 of N selected` counter. `button "Select by"` switches the selection mode.
- `rename-fixed`: the default `Fixed name` mode, with `textbox "New object type name"` or `textbox "New activity name"`.
- `rename-attribute`: `button "Name by"` → `Attribute value` swaps the textbox for an attribute picker and shows a radio group for entities without a value: `Keep type`, `Drop` (along with their relations), or a fallback name.
- `rename-validate`: the pipeline card shows `Pick at least one object type`, `Enter a new name`, or `Must differ from the current name` until the step is valid.

## How to get to it (user POV)

- Open `Ocel Editor` with an OCEL selected, choose `Add edit`, then `Rename Object Type` or `Rename Activity`.

## Driving it with Playwright (drive.mjs)

Preconditions:

- `doctor.sh` is all `ok`. `Container Logistics` is imported via `importDefaultOcel` in this browser session.

- **Add the step.** Run `openEditor(page)`, then `getByRole("button", { name: "Add edit" }).click()` and `getByRole("menuitem", { name: "Rename Object Type" }).click()`. `heading "1. Rename Object Type"` appears, and the card says `incomplete` / `Pick at least one object type`.
- **Select types.** In `main`, click `option "Truck 6"` and `option "Forklift 3"`. The panel reads `2 of 7 selected`.
- **Name them.** Fill `textbox "New object type name"` with `Equipment`. `incomplete` disappears from the card.
- **Save and prove.** Follow [save-as-ocel.md](./save-as-ocel.md) with the name `cl-equipment`. On `cl-equipment`, Log Overview shows `Objects: 13,882 of 6 object types` and `Events: 35,372 of 14 activities`, and a new rename step lists `option "Equipment 9"`. On `Container Logistics`, Log Overview still shows `13,882 of 7 object types`.
- **Proof.** Run `node scripts/drive.mjs <run> journeys/rename-object-type.mjs`. It produces the shots `step-configured`, `save-dialog`, `saved-overview`, `saved-object-types`, and `source-unchanged`, and logs the session read-back.

## Gotchas

- Option names include counts, and counts change on the saved OCEL (`Equipment 9`). Build names from the reference numbers in the README.
- Rename Activity has a `textbox "Search"` above its list, while Rename Object Type does not. Do not rely on the search box for object types.
- The attribute mode is not covered by a journey yet. Pick an attribute that exists for the selected types (see Log Overview → Attribute Info).
