# Status Flow Samples
 
| Sample | Status |
|--------|--------|
| [cap-status-flow](cap-status-flow) | Available |
| [rap-status-flow](rap-status-flow) | Available |
 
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
 
The same status flow as a managed RAP business object with draft and a Fiori elements app, including live UI updates through event-driven side effects. Requires ABAP Platform 2025 (SAP_BASIS 816) or later.
 
### How it works
 
- `get_instance_features` allows `check` and `reset` only in the right status. RAP enforces this on the server and enables or disables the buttons.
- `check` sets `Checking`. After the save, the Background Processing Framework (bgPF) runs the check and sets `Checked`, or `NeedsCorrection` if it fails.
- The saver then raises the `statusChanged` event. The `side effects` in the behavior definition make Fiori reload the status over WebSocket.
 
### Structure
 
| Object                                 | Content                                          |
|----------------------------------------|--------------------------------------------------|
| `ZR_SAMPLE`                            | CDS table entity and behavior definition         |
| `ZBP_R_SAMPLE`                         | Behavior pool: actions, feature control, saver   |
| `ZCL_SAMPLE_CHECK_OP`                  | bgPF operation with the async check              |
| `ZSAMPLESTATUS`, `ZSAMPLESTATUSCODE`   | Status type and code list                        |
| `ZC_SAMPLE`                            | Projection, projection behavior, UI annotations  |
| `ZUI_SAMPLE_STATUSFLOW_O4`             | OData V4 UI service binding                      |
 
### Run
 
1. Pull the repository with [abapGit](https://abapgit.org) and activate all objects.
2. Run `ZCL_SAMPLE_FILL_STATUS` as a console application (F9) to fill the status code list.
3. In `SBGRFCCONF`, create the inbound destination `BGPF` (no server group, no queue prefix) and make sure a supervisor destination exists. Without them, samples stay in `Checking`.
4. In `SICF`, activate `/sap/bc/apc/sap/odata`. Without it, the UI does not update by itself.
5. Publish the service binding `ZUI_SAMPLE_STATUSFLOW_O4` and open the preview of `Sample`.
 
