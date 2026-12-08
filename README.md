# Status Flow Samples

| Sample | Status |
|--------|--------|
| [cap-status-flow](cap-status-flow) | ✅ Available |
| [rap-status-flow](rap-status-flow) | 🚧 Coming next |

## cap-status-flow

A CAP service with a Fiori Elements app that shows status transitions using `@flow.status`, plus live UI updates through WebSocket side effects.

### Flow

```
New (N) --check--> Checking (C) --async--> Checked (CD) | NeedsCorrection (NC) --reset--> New (N)
```

- **check**: allowed from `New` and sets `Checking`. Declared with `@from`/`@to`; CAP handles it on its own.
- **async check**: queued with `cds.queued`. It sets `Checked`, or `NeedsCorrection` if it fails.
- **reset**: allowed from `Checked` or `NeedsCorrection` and sets `New`.

### How it works

- `@flow.status` makes CAP generate the action buttons, `@Core.OperationAvailable` and `@Common.SideEffects`. No hand-written UI annotations are needed for these.
- When the check finishes, the server emits the `checked` event over WebSocket (`@cap-js-community/websocket`).
  `@Common.SideEffects #checked` then makes Fiori reload `Status`.

### Structure

| Path                                           | Content                               |
|------------------------------------------------|---------------------------------------|
| `cap-status-flow/db/schema.cds`                | `Sample` entity, `StatusCode` enum     |
| `cap-status-flow/srv/sample.cds`               | Service, actions, flow annotations     |
| `cap-status-flow/srv/sample.ts`                | Async check and `checked` event        |
| `cap-status-flow/app/project1/annotations.cds` | UI annotations, WebSocket side effect  |

### Run

```bash
cd cap-status-flow
npm install
npm run watch-project1
```

Opens the Fiori app at http://localhost:4004/project1/index.html (mock user: `alice`).

## rap-status-flow

🚧 Coming next: the same status flow implemented with the ABAP RESTful Application Programming Model (RAP).
