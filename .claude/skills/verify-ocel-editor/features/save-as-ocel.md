# Save as new OCEL

The pipeline's complete steps run in order on the current OCEL. `Save as new OCEL` adds the result to the session as a new OCEL under the entered name. The source OCEL stays as it was. Incomplete steps are skipped.

## Sub-features

- `save-open`: `button "Save as new OCEL"` in the `Pipeline` header. It is disabled while the pipeline has no complete step.
- `save-name`: the popover's `textbox "Name of the new OCEL"`. `Save` stays disabled while the name is blank, and Enter in the textbox saves too.
- `save-error`: a failed save shows `Saving the OCEL failed.` or the backend's detail in red under the textbox.
- `save-result`: the new OCEL appears in the header combobox and on the Resources page.

## How to get to it (user POV)

- Build at least one complete step in `Ocel Editor`, then choose the save icon at the top of the `Pipeline` panel.

## Driving it with Playwright (drive.mjs)

Preconditions:

- `doctor.sh` is all `ok`. `Container Logistics` is imported, and the pipeline has one complete step (for example the rename in [rename.md](./rename.md)).

- **Open.** Run `getByRole("main").getByRole("button", { name: "Save as new OCEL" }).click()`. `textbox "Name of the new OCEL"` appears.
- **Save.** Fill the textbox with the new name, then run `getByRole("button", { name: "Save", exact: true }).click()`. The popover closes, which means `textbox "Name of the new OCEL"` detaches.
- **Side effect.** Run `api("/modules/ocel/v1/ocels")`. The list holds both the source name and the new name.
- **Second view.** Run `switchOcel(page, name)`, then check Log Overview counts that reflect the edit.
- **Proof.** `journeys/rename-object-type.mjs` covers this end to end.

## Gotchas

- `Save` is an exact-name match. Without `exact: true`, `Save as new OCEL` also matches.
- Wait for the popover to detach, not for a notification. A successful save shows no toast.
- A save with only incomplete steps is not possible, because the button stays disabled. That is expected, not a failure.
