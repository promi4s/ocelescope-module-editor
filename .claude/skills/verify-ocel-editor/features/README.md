# Ocel Editor verification map

This directory is the maintained source for verifying the Ocel Editor in this instance's web UI. Read this index before driving, then use the matching feature file as the recipe. Scripts are in `../scripts/` and proven journeys are in `../journeys/`.

## Baseline preconditions

- Launch an isolated stack with `scripts/launch.sh` and wait for `READY <run-dir>`. Never drive the user's own servers on 3000/8000, or any port this run did not open.
- Run `scripts/doctor.sh <run-dir>`. Every line must be `ok`.
- Each `drive.mjs` run starts with a new browser context, so the **backend session is empty** and the **editor pipeline is empty**. Every journey imports `Container Logistics` through the UI with `importDefaultOcel`. It is the only default OCEL.
- Reference numbers for `Container Logistics`: 35,372 events of 14 activities, 13,882 objects of 7 object types, 2023-05-22 11:54 to 2024-08-21 16:20.
- Object types and counts: `Handling Unit 10,553`, `Container 1,999`, `Customer Order 600`, `Transport Document 594`, `Vehicle 127`, `Truck 6`, `Forklift 3`.
- Activities and counts: `Collect Goods 10,553`, `Load Truck 10,553`, `Pick Up Empty Container 1,995`, `Drive to Terminal 1,989`, `Weigh 1,989`, `Bring to Loading Bay 1,969`, `Load to Vehicle 1,966`, `Place in Stock 1,814`, `Register Customer Order 600`, `Book Vehicles 594`, `Create Transport Document 594`, `Order Empty Containers 593`, `Depart 127`, `Reschedule Container 36`.

## Driving conventions

- Open the editor with `openEditor(page)`. The nav link is `Ocel Editor` and the URL is `/ocelEditor/editor`.
- Add a step with `button "Add edit"`, then a `menuitem` from the menu: `Rename Object Type`, `Rename Activity`, `Add Objects`, `Add Events`, `Add E2O Relations`, `Add O2O Relations`, `Merge Objects`. The step panel opens in `main` with `heading "<n>. <kind>"`.
- The pipeline card on the right shows `incomplete` and the first problem until the step is valid. Wait for `incomplete` to detach before saving.
- Scope option clicks to `page.getByRole("main")`. Option names include the count (`"Truck 6"`).
- Switch the current OCEL with `switchOcel(page, name)` (the header `combobox`).
- Wait for a named row, cell text, or option, never a fixed sleep.

## Proof and skip reporting

- Capture the configured step and the resulting state with `shot()`, not only the final screen.
- An edit is proven when its result is saved with `Save as new OCEL` and read back in a second view: the backend session list via `api("/modules/ocel/v1/ocels")`, Log Overview for the saved OCEL, or option counts in a fresh step on the saved OCEL. Also check that the source OCEL is unchanged.
- `journey.log` must end in `PASS`. Report any `console.error`, `pageerror`, or `http 5xx` lines even on a pass.
- Record the run's `GIT_REV` and the evidence path with every claim.
- When a path is unreachable, report the attempted step and the unmet precondition. Never report a skipped entry point as verified through a different one.

## Feature entry contract

Each feature file starts with an H1 title and one paragraph describing the user-visible behavior. It then uses exactly four H2 sections, in this order: `Sub-features`, `How to get to it (user POV)`, `Driving it with Playwright (drive.mjs)` (starting with `Preconditions:`), `Gotchas`. Keep implementation detail out. Name only user paths, stable handles, required state, and observable proof.

## Features

- [Rename object types and activities](./rename.md) covers merging types into one fixed name or splitting them by an attribute. Proven by `journeys/rename-object-type.mjs`.
- [Save as new OCEL](./save-as-ocel.md) covers turning the pipeline into a new OCEL in the session. Proven by `journeys/rename-object-type.mjs`.
- [Add objects and events](./add-entities.md) covers new entities from a typed id list or an uploaded CSV mapping. Not yet proven.
- [Add E2O and O2O relations](./add-relations.md) covers relating selected events or objects, manually or from a mapping. Not yet proven.
- [Merge objects](./merge-objects.md) covers replacing several objects by one new object. Not yet proven.

Not yet mapped: reordering and removing pipeline steps (`button "Drag to reorder"`, `button "Remove step"`), the `Select by` modes of selections, and the pipeline surviving a reload.
