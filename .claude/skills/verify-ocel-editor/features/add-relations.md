# Add E2O and O2O relations

The `Add E2O Relations` step relates every selected source event to every selected target object. `Add O2O Relations` relates every selected source object to every other selected target object. Both can instead take the relations an uploaded CSV mapping lists. Relations the log already has, and ids it does not have, are left out.

## Sub-features

- `rel-manual`: the `radio "Manually"` mode with `button "Source events"` (or `"Source objects"`) and `button "Target objects"` selection lists, each with `Select by`, `Select all`, `Invert selection`, and `Select none`.
- `rel-qualifier`: `textbox "Qualifier"` sets the qualifier of the new relations.
- `rel-mapping`: `radio "From an OCEL mapping"` with a CSV that has `ocel:eid` and `ocel:oid` (E2O) or `ocel:oid_1` and `ocel:oid_2` (O2O), plus an optional `ocel:qualifier`.

## How to get to it (user POV)

- Open `Ocel Editor`, choose `Add edit`, then `Add E2O Relations` or `Add O2O Relations`.

## Driving it with Playwright (drive.mjs)

Preconditions:

- `doctor.sh` is all `ok`. `Container Logistics` is imported via `importDefaultOcel`.

- **Configure O2O.** Add `Add O2O Relations`. In the source list, click `option "Truck 6"`. In the target list, click `option "Forklift 3"`. Fill `textbox "Qualifier"` with `works with`.
- **Save and prove.** Save as `cl-o2o`. Object and event counts stay the same. Prove the new relations through a second view that shows O2O relations for a truck, for example Ocelot's object view on `cl-o2o`. Expect 18 new relations (6 trucks × 3 forklifts) with the qualifier `works with`.
- **Proof.** No journey yet.

## Gotchas

- Not yet proven, and no second view for O2O relations is mapped yet. Find one (Ocelot) before claiming the feature works. Log Overview counts do not change.
- Both lists for O2O have the same option names. Locate each list through its header button (`Source objects` and `Target objects`), not by option name alone.
