---
name: verify-ocel-editor
description: Launch an isolated Ocelescope instance with the Ocel Editor module (FastAPI backend + Next.js web UI) on free ports with scratch data, drive the Editor page with Playwright like a user, and capture screenshot, ARIA and API evidence. Use to prove an Ocel Editor change (rename, add objects/events/relations, merge objects, save as new OCEL) works in the real app, not just in typecheck.
---

# Verify the Ocel Editor in the real app

This repo is an Ocelescope instance. Its primary surface is the **web UI** (`app/`, Next.js pages router) with the local **Ocel Editor** module (`frontend-modules/ocel-editor`, page `/ocelEditor/editor`) and its FastAPI routes (`backend-modules/ocel-editor`, mounted at `/modules/ocelEditor/v1`). The UI proxies every API call through `/api/external/*` to the backend, and every request carries an `ocelescope-session-id` header. Sessions and OCELs live only in backend memory and temp files. The published modules (Resources, Log Overview, Log Filter, Ocelot) are covered by the main Ocelescope repo's `verify-ocelescope` skill. This skill uses them only to get logs in and read results back.

Run every helper from the repo root, with `S=.claude/skills/verify-ocel-editor`.

## Isolation rules (read first)

- The user often runs `pnpm run dev` on **3000/8000**. **Never drive, stop, or reuse an instance this run did not start.** Never kill anything by port or process name.
- `launch.sh` picks free ports starting at **8201** (backend) and **3201** (frontend). It skips ports that are listening or published by docker. The main repo's skill uses 8101/3101, so both can run at once.
- Next.js refuses a second `next dev` in `app/`, so launch copies the app shell to `.verify-app-<run>` at the repo root. The copy sits at the same depth as `app/`, so the `../frontend-modules/...` tsconfig paths resolve, and `node_modules` is a symlink. That copy is **verification scaffolding**. It is listed in `.git/info/exclude` and deleted by cleanup.
- The backend gets a scratch `DATA_DIR` (a copy of `data/` with the 1 default OCEL), an empty `PLUGIN_DIR`, and `TMPDIR` inside the run dir. It runs without `.env`.
- Several runs can coexist. Each gets its own `RUN_ID`, ports, and dirs.

## One-time setup

```sh
$S/scripts/setup-tools.sh
```

This installs Playwright and Chromium into `~/.cache/ocelescope-verify/tools`, outside the repo. The main repo's skill uses the same directory. Override it with `VERIFY_TOOLS`. Repo deps must be installed (`pnpm run init`), and the editor's generated API client must exist. `launch.sh` refuses to start without `frontend-modules/ocel-editor/src/api/ocelEditor.ts`. Create it with `pnpm run build:modules`.

## Launch

```sh
RUN_ID=my-check $S/scripts/launch.sh        # RUN_ID optional; default is a timestamp
```

- Backend: `uv run --frozen ocelescope-backend serve --host 127.0.0.1 --port $BACKEND_PORT` with `FRONTEND_URL`, `DATA_DIR`, `PLUGIN_DIR`, `TMPDIR`, and `EXPOSE_ERROR_DETAILS=true`.
- Frontend: `next dev --hostname 127.0.0.1 --port $FRONTEND_PORT` in the app copy, with `EXTERNAL_API_BASE_URL=http://127.0.0.1:$BACKEND_PORT`.
- Each process runs in its own process group (`setsid`). PIDs go in `$RUN_DIR/state/*.pid`, logs in `$RUN_DIR/state/logs/{backend,frontend}.log`.
- **Ready** means the script prints `READY /tmp/ocel-editor-verify/<run>` and the env block. By then the backend has served `/modules/ocel/v1/default` and Next.js has compiled and served `/ocelEditor/editor`. A cold first compile takes about 20–60 s.
- `$RUN_DIR/env` holds `FRONTEND_URL`, `BACKEND_URL`, `EVIDENCE`, `GIT_REV`, and the rest.

There is no migration or seed step. An empty session is the starting state. The one default OCEL, **Container Logistics**, is imported from the Resources page.

## Doctor

```sh
$S/scripts/doctor.sh /tmp/ocel-editor-verify/<run>
```

This check is read-only. It checks:

- Both process groups are alive, and the ports belong to **this run's** process groups.
- The backend issues session ids and lists exactly 1 default OCEL, which proves the scratch `DATA_DIR`.
- The backend serves the ocelEditor module. An empty `POST /modules/ocelEditor/v1/mappings` returns 422.
- The frontend proxies to this backend and renders the Editor page.
- The checkout is still at the launch revision (`<sha>[-dirty]` over `app/`, `backend-modules/`, and `frontend-modules/`).

It exits non-zero on any `FAIL`. Run it first whenever anything looks off. If the revision check fails, relaunch. `next dev` hot-reloads, but the backend runs without `--reload`.

## Drive

```sh
node $S/scripts/drive.mjs /tmp/ocel-editor-verify/<run> $S/journeys/rename-object-type.mjs
HEADED=1 node $S/scripts/drive.mjs ...     # visible browser for debugging
```

`drive.mjs` opens a fresh Chromium context. A fresh context has an empty `localStorage`, so every journey starts in a **new, empty backend session** with an empty editor pipeline. It then calls the journey's default export with:

| arg               | meaning                                                                                                                       |
| ----------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| `page`, `context` | Playwright objects, viewport 1440x900                                                                                         |
| `base`            | `FRONTEND_URL`                                                                                                                |
| `shot(label)`     | writes `NN-label.png` (full page) and `NN-label.aria.yml` (ARIA snapshot of `body`)                                           |
| `api(path, init)` | `fetch` to the backend **with the browser's session id**, logged with status and body. Use it only to read side effects back. |
| `log(msg)`        | appends to `journey.log`                                                                                                      |
| `out`, `env`      | the evidence dir for this journey, and the run env                                                                            |

It logs `console.error`, page errors, and HTTP 5xx responses to `journey.log`, takes a `failure` shot on any throw, and exits 1. `journeys/lib.mjs` exports these helpers:

- `importDefaultOcel(page, base, "Container Logistics")`
- `navTo(page, linkLabel, path)`
- `openEditor(page)`, which opens the Editor and waits for the `Pipeline` heading
- `switchOcel(page, name)`, which picks an OCEL in the header combobox

Shipped journeys (proven):

- `journeys/rename-object-type.mjs` imports Container Logistics and adds a Rename Object Type step that renames `Truck` and `Forklift` to `Equipment`. It saves the result as `cl-equipment`, then checks three things. The backend session holds both logs. Log Overview for `cl-equipment` shows `13,882 of 6 object types`, and the editor lists `Equipment 9`. The source log still shows `13,882 of 7 object types`.

For a new journey, write a `.mjs` file in the scratchpad or `journeys/`, following the recipes in `features/`. Prefer ARIA roles and names. Scope option clicks to `page.getByRole("main")`, because the editor panel and the header both hold listboxes.

## Evidence

Everything for run `<run>` lands under `/tmp/ocel-editor-verify/<run>/evidence/`:

- `<journey>/NN-*.png` and `NN-*.aria.yml`: the action and the resulting state at each step
- `<journey>/journey.log`: steps, API read-backs, console errors, 5xx responses, and PASS or FAIL with the stack trace
- `logs/backend.log` and `logs/frontend.log`, copied in by cleanup

Proof standards:

- Drive the real user path: the `Add edit` menu, the step panel, `Save as new OCEL`, and the header combobox. Do not call `POST /modules/ocelEditor/v1/{ocel_id}/save` or `/views` to create the state you claim to prove. `api()` is only for reading side effects back.
- Shoot the configured step before saving and the result after, not just the final screen. The ARIA snapshot is the assertion artifact. The screenshot is for humans.
- Prove an edit in a second view: the backend session list (`/modules/ocel/v1/ocels`), Log Overview counts for the saved OCEL, and the option counts in a fresh editor step on the saved OCEL. Also check that the **source OCEL is unchanged**, because the editor must never edit in place.
- `journey.log` must end in `PASS` with no unexpected `console.error`, `pageerror`, or `http 5xx` lines. Report any you see, even on a pass.
- No mocks. The default OCEL comes from the real `data/` copy.
- Report the run's `GIT_REV` together with the evidence path.

## Cleanup

```sh
$S/scripts/cleanup.sh /tmp/ocel-editor-verify/<run>
```

This sends SIGTERM, then SIGKILL, to **this run's two process groups only**, using the recorded PGIDs. It deletes `.verify-app-<run>` and `$RUN_DIR/state` (scratch data, plugins, and session temp files). It copies the logs into `evidence/logs/` and lists what survives. **`evidence/` is never deleted.** Run cleanup after every run, failed attempts included. Afterwards, `ss -ltn | grep -E ':(8201|3201)\b'` (or the run's ports) prints nothing, and `git status` is unchanged.

When the evidence is no longer needed, remove it yourself with `rm -rf /tmp/ocel-editor-verify/<run>`.

## Helpers

| script                   | invocation                                                                             |
| ------------------------ | -------------------------------------------------------------------------------------- |
| `scripts/setup-tools.sh` | `$S/scripts/setup-tools.sh` (once per machine)                                         |
| `scripts/launch.sh`      | `[RUN_ID=x] [BACKEND_PORT=n] [FRONTEND_PORT=n] [VERIFY_ROOT=dir] $S/scripts/launch.sh` |
| `scripts/doctor.sh`      | `$S/scripts/doctor.sh <run-dir>`                                                       |
| `scripts/drive.mjs`      | `[HEADED=1] node $S/scripts/drive.mjs <run-dir> <journey.mjs>`                         |
| `scripts/cleanup.sh`     | `$S/scripts/cleanup.sh <run-dir>`                                                      |

## Feature map

Read [`features/README.md`](features/README.md) before driving. It is the maintained list of the editor's user-facing features, with entry points and proofs. A proof through one convenient entry point is incomplete when the map lists others.
