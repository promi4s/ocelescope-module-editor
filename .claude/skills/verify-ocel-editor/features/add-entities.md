# Add objects and events

The `Add Objects` and `Add Events` steps add new entities to the saved copy. Each new entity comes from an id typed into a list or from a row of an uploaded CSV mapping. Ids the log already has, and entities without a type (objects) or an activity and timestamp (events), are skipped.

## Sub-features

- `add-manual`: the `radio "Manually"` mode with `combobox "New object ids"` / `combobox "New event ids"`. Commas, tabs, and new lines separate ids.
- `add-objects-type`: `combobox "Object type"` sets the type of new objects.
- `add-events-fields`: `combobox "Activity"` and `textbox "Timestamp"` set the activity and time of new events.
- `add-mapping`: `radio "From an OCEL mapping"` shows `OCEL mapping` (a searchable select) and an upload button, `button "Upload a CSV as an OCEL mapping"`. The CSV needs `ocel:oid` for objects or `ocel:eid` for events, and may carry `ocel:type`, `ocel:activity`, `ocel:timestamp`, and further columns. The values entered in the step only fill in where the mapping has none.

## How to get to it (user POV)

- Open `Ocel Editor`, choose `Add edit`, then `Add Objects` or `Add Events`.

## Driving it with Playwright (drive.mjs)

Preconditions:

- `doctor.sh` is all `ok`. `Container Logistics` is imported via `importDefaultOcel`.

- **Add objects manually.** Add `Add Objects`. Type `crane-1, crane-2` into `combobox "New object ids"` and press Enter, then type `Crane` into `combobox "Object type"`. The card loses `incomplete`.
- **Save and prove.** Save as `cl-cranes` (see [save-as-ocel.md](./save-as-ocel.md)). On `cl-cranes`, Log Overview must show `13,884 of 8 object types`. On `Container Logistics`, it must still show `13,882 of 7 object types`.
- **Mapping path.** Write a CSV with an `ocel:oid,ocel:type` header to the journey's `out` dir. Choose `From an OCEL mapping`, then run `page.setInputFiles` on the file input behind `button "Upload a CSV as an OCEL mapping"`. Pick the uploaded mapping in `OCEL mapping` and save. The read-back is the same as for the manual path.
- **Proof.** No journey yet. Expected shots: `step-configured`, `saved-overview`, and `source-unchanged`.

## Gotchas

- Not yet proven. The handles come from the live ARIA tree, but the numbers above are expectations derived from the reference counts, not observed results.
- The id input is a tags combobox. Typed text only becomes an id after Enter or a separator.
- Event timestamps are stored as naive UTC. A timezone-aware value shifts by its offset.
