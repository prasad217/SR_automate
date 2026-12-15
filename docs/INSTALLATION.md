# Install and run v1.1.4

The product supports Screening Questions, Job-Specific Questions and Question Sets in one desktop flow. Runtime requirements: Windows, Power Automate Desktop, Chrome with Microsoft's Power Automate extension, Windows PowerShell 5.1 and an existing manually authenticated SmartRecruiters test browser session. Node, Python, Codex, hosting and AI services are development tools only; none is required to run the five supplied pages.

> **If the new RunScript diagnostic still shows Unknown action:** use the [native PowerShell action repair guide](../pad/native_repair/README.md) instead of repeatedly pasting unsupported action identifiers. The native action availability and clipboard schema must be confirmed on the installed PAD build. All four complete PowerShell editor inputs are supplied.

## Dedicated tenant identifier prompt (2026-12-15)

A new run now displays a separate foreground **SmartRecruiters - enter test tenant ID** dialog after the workbook is read and before configuration settings. Enter the exact identifier inside parentheses in the approved Test / Demo / Sandbox browser banner, without parentheses. It is not an API key, password, or URL. Invalid/blank input keeps the dialog available for correction or cancellation. The settings form displays the supplied ID; browser identity checks, authorization and write approval remain unchanged. Cancel stops before browser access. Resume uses the previously approved checkpoint identity and existing resume safeguards. Native Windows/PAD verification of this change is NOT_RUN. Stop the existing flow and replace WorkbookReader, DispatchRequest and ReportEngine with current files before starting a fresh Analyze run.

## Foreground dialog update (2026-12-15)

The user confirmed the PowerShell action is recognized and the initial SmartRecruiters run popup appeared in PAD. Earlier it appeared to stall while waiting for an unseen dialog. This targeted update gives startup, workbook/checkpoint selection, resume confirmation and batch approval an explicit topmost dialog owner; the settings form is also topmost and shown on the taskbar. Yes/No prompts default to No; explicit Yes remains required for resuming a write or approving a batch. No approval, validation or execution safeguards were removed. This is a visibility improvement, not a guaranteed fix for every Windows foreground or desktop-session restriction. The action selector `Scripting.RunPowershellScript.RunScript`, engine version and checkpoint format remain unchanged. The four embedded runtime scripts and four native-repair editor inputs were updated from the same source. Native execution of this patch is NOT_RUN.

Stop any existing run normally before replacing actions. Refresh GitHub and replace WorkbookReader, DispatchRequest and ReportEngine from the current `pad/` directory. Keep Main and LibraryLookupEngine unchanged if already installed. Start a fresh authorized test run and select No, then a small workbook, then Analyze. If a prompt does not appear, do not leave it running indefinitely; stop and report the specific action and whether a dialog was visible. Do not resume or retry an uncertain write without reconciliation.

## PAD 2.74 selector correction — installation blocker

The previous identifiers `Scripting.RunPowershellScript.RunPowershellScript` and `System.RunPowershellScript` were rejected in the reported PAD designer. The current full identifier is `Scripting.RunPowershellScript.RunScript`, verified against Joe Green's [PAD Robin Action KB](https://github.com/JoeG592/pad-robin-action-kb), CC BY 4.0, version 3.5.1, PAD build 2.74.00215.26322. The KB reports zero-error paste tests on PAD 2.74. This is independent published evidence, not a native test on your laptop. Microsoft explains that copied action signatures can change between versions: https://learn.microsoft.com/en-us/power-automate/desktop-flows/designer-workspace.

**First paste only `pad/diagnostics/05_RunScript.txt` into a separate regular desktop flow.** It must appear as Run PowerShell script, not Unknown action, and return `PAD_PASTE_OK`. The current complete files directly under `pad/` contain the same selector in all four PowerShell actions. Replace only WorkbookReader, DispatchRequest and ReportEngine in an existing flow (or install all five in a new flow). Refresh GitHub and use Raw; old probes 02–04 and `legacy_action/` are historical failed candidates. Probe 06 demonstrates the separately published timed selector; it is diagnostic only and is not used in the full flow, which includes interactive dialogs. Do not mix variants or run with designer errors.

If probe 05 fails, add **Run PowerShell script** from the native Actions pane and copy that single action into Notepad; send its text and the installed PAD version. Use the native repair guide if it is available. If the action is absent or restricted, consult approved IT support; Microsoft documents missing actions due to certificate revocation connectivity and policy restrictions. Do not change corporate security settings or bypass restrictions. Native Windows, PAD and live execution remain NOT_RUN.

## Paste the complete pages

1. Create one new desktop flow. Preserve prior versions.
2. Keep the default `Main` page. Create exactly four subflows: `WorkbookReader`, `LibraryLookupEngine`, `DispatchRequest`, `ReportEngine`. Use shared/global flow variables.
3. After the RunScript diagnostic probe succeeds, open the current UTF-8 files below in `pad/`, copy each entire file, and paste into its corresponding PAD action canvas in this order.

| Order | Complete file | Destination |
| --- | --- | --- |
| 1 | `pad/WorkbookReader.txt` | WorkbookReader |
| 2 | `pad/LibraryLookupEngine.txt` | LibraryLookupEngine |
| 3 | `pad/DispatchRequest.txt` | DispatchRequest |
| 4 | `pad/ReportEngine.txt` | ReportEngine |
| 5 | `pad/MAIN.txt` | Main |

All PowerShell, JavaScript and dashboard code is embedded. No script paths, credentials, UI-element repository or manual assembly of snippets is required. The three engines share LibraryLookupEngine; separate pages for each engine would add orchestration overhead. The files use PAD clipboard action text, not a claimed native import archive. Six embedded scripts passed source-equivalence checks; embedded JavaScript syntax passed, PowerShell syntax was not run here. 48 static action lines passed reference/interpolation checks. Native PAD paste and Windows 5.1 execution have **not** been performed. Installed-version action syntax remains a native acceptance requirement; preserve the exact error and PAD version if pasting fails.

## Run a workbook

1. Manually sign in to the explicitly authorized test/demo/sandbox tenant in Chrome. Leave its intended SmartRecruiters tab open. The visible tenant banner must identify a test environment and include the exact tenant identifier in parentheses. No credentials or browser cookies are read or stored by this solution.
2. Run Main. Choose No for a new workbook, or Yes to resume a saved checkpoint.
3. Select XLSX/XLSM. Parsing reads OOXML directly; Excel and macros are never launched.
4. Detected modules are preselected. Select any of the three modules; Question Sets can run independently against an existing Screening library. Select Analyze, Create or Update. Update also creates missing records. Create reports differing existing records as conflicts and skips identical records.
5. Enter the exact test tenant identifier. Choose AUTO, FULL or TARGETED discovery. AUTO uses scoped exact target search for at most 25 canonical references and full discovery otherwise; FULL is available for larger libraries and uncertain target searches. Select explicit import policies for hidden rows or blank Diversity only when independently established for that workbook.
6. Confirm that you are authorized to use the **captured same-origin integration**. This records your authorization; it grants no application permissions. Historical browser endpoints are not claimed to be documented public APIs. Without this authorization discovery stops. All network operations use the existing signed-in browser; no separate authentication is configured.
7. Review the opened dashboard and run-local plan.json, including source rows, field dispositions and every proposed write. Approve the complete batch. Approval explicitly includes activation of sets marked Active = Yes, after inactive creation and independent configuration readback. Cancel if any requested configuration or tenant differs.
8. Leave the browser available while the flow runs. The final dialog supplies the run directory. Open dashboard.html, report.json or report.csv there. Snapshots refresh every 20 outcomes, on coded errors/halts and at completion; the durable journal retains each actual outcome.

Fictional `Fixtureland` organization values in samples must be replaced by your approved test tenant's exact metadata before live use. No missing organization criterion defaults to All. Question Set new assignments default Required/visibility to false if omitted, existing flags are preserved, and new sets default inactive/pictures false. Review these explicit policies in plan.json before approval.

## Pause, recovery and review

Stop PAD to pause; do not start a second execution. Resume the same checkpoint.json after confirming the previous worker has stopped. A resumed worker has a new identity and cannot take over an active lease. Wait 120 seconds after the prior worker's last activity before takeover. A different unresolved run cannot take over the tenant lock. Resume that owning run rather than deleting its lock.

Pending write intent causes independent reconciliation. It never causes an automatic repeated POST, PUT or Save. If no unique complete match is found, WRITE_UNCONFIRMED halts for review. A verified inactive set after 422 is retained and reported; do not recreate it. Use a fresh, reviewed Update batch only after resolving the reported conflict. No automatic deletion or rollback is implemented.

Session expiry, wrong tenant, permission failure and throttling halt the flow. Sign in manually and resume after the cause is resolved. No security challenge is bypassed. Safely cancelled pre-save drafts and independent validation failures can continue to other records.

Reports and recovery files contain configuration text and approved rejection-email content. Keep the run directory private and delete it according to your data-retention policy after acceptance. Do not share run folders containing client configuration.

## Native acceptance still required

Use only fictional records in an explicitly authorized test tenant. Confirm all five pages paste; run Analyze first; test all eight variants in both scopes, identity-preserving updates, duplicate reruns, native editor controls, independent persisted text size, inactive set creation, retained assignments/order/flags, explicit activation, 422 recovery, session expiry, page refresh/context rehydration, stop/resume and worker exclusion. Compare dashboard totals with the journal. No native PAD or live SmartRecruiters success is claimed in this delivery. See CAPABILITIES.md for precise gated fields and evidence still needed.

## v1.1.4 update and report files

Preserve both v1.1.3 archives and any earlier unresolved checkpoints. Install v1.1.4 into a new flow using the same five-page order above. Old-version checkpoints are rejected because approved plans must be validated under the new rules; finish unresolved older runs with their preserved runtime before starting a new batch. Corrected workbooks should use Analyze then Update: successful existing records are independently matched, and failed inactive sets retain their IDs.

Every planned execution creates execution.csv, execution.json, errors.csv, errors.json and dashboard.html. The legacy report files remain available. Error rows include source, identities, criteria, conflict, action, correction and lifecycle statuses. Exact redundant assignments have explicit INFO entries. Known activation failures preserve inactive records and continue; genuinely uncertain writes and security/integrity failures still halt for reconciliation.

Do not upgrade an unresolved checkpoint in place; preserve the earlier runtime and reconcile any earlier attempted writes under authorized supervision before starting a fresh v1.1.4 batch. v1.1.4 uses a new checkpoint version so old approvals cannot bypass the new checks. Read receipts are discarded on resume; any prior write still requires read-only reconciliation.

## New integrity safeguards

Question Set rows with missing ownership or ambiguous advertisement type block their table. Explicit set name and Public/Internal type are recommended on each row or via actual Excel merged ranges. Missing question names block the affected set. Default/unknown-default sets cannot be updated. Failed same-batch question operations block dependent sets. See CRITICAL_GAP_FIXES_V113.md.

## Combined release transport and recovery

The application enforces a 50,331,648-character Base64 transfer ceiling (48 MiB of Base64 characters, not a measured PAD capacity). An oversized transfer stops safely or produces an unknown-response outcome that must be reconciled. Do not manually retry a write. Resolve the existing run before planning a smaller batch. Windows PowerShell 5.1 and native PAD execution remain NOT_RUN.
