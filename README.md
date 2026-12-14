# SmartRecruiters Universal Configuration Automation v1.1.4 — Office transfer

This is a reduced transfer copy of the combined v1.1.4 release, not a new version. Runtime/source/template files are unchanged; the PAD clipboard serialization has received a compatibility update. Historical folders, evidence captures and matrices, prior execution reports and test outputs are omitted. The full release remains the authoritative development package.

> **If the new RunScript diagnostic still shows Unknown action:** use the [native PowerShell action repair guide](pad/native_repair/README.md) instead of repeatedly pasting unsupported action identifiers. The native action availability and clipboard schema must be confirmed on the installed PAD build. All four complete PowerShell editor inputs are supplied.

## PAD 2.74 selector correction — installation blocker

The previous identifiers `Scripting.RunPowershellScript.RunPowershellScript` and `System.RunPowershellScript` were rejected in the reported PAD designer. The current full identifier is `Scripting.RunPowershellScript.RunScript`, verified against Joe Green's [PAD Robin Action KB](https://github.com/JoeG592/pad-robin-action-kb), CC BY 4.0, version 3.5.1, PAD build 2.74.00215.26322. The KB reports zero-error paste tests on PAD 2.74. This is independent published evidence, not a native test on your laptop. Microsoft explains that copied action signatures can change between versions: https://learn.microsoft.com/en-us/power-automate/desktop-flows/designer-workspace.

**First paste only `pad/diagnostics/05_RunScript.txt` into a separate regular desktop flow.** It must appear as Run PowerShell script, not Unknown action, and return `PAD_PASTE_OK`. The current complete files directly under `pad/` contain the same selector in all four PowerShell actions. Replace only WorkbookReader, DispatchRequest and ReportEngine in an existing flow (or install all five in a new flow). Refresh GitHub and use Raw; old probes 02–04 and `legacy_action/` are historical failed candidates. Probe 06 demonstrates the separately published timed selector; it is diagnostic only and is not used in the full flow, which includes interactive dialogs. Do not mix variants or run with designer errors.

If probe 05 fails, add **Run PowerShell script** from the native Actions pane and copy that single action into Notepad; send its text and the installed PAD version. Use the native repair guide if it is available. If the action is absent or restricted, consult approved IT support; Microsoft documents missing actions due to certificate revocation connectivity and policy restrictions. Do not change corporate security settings or bypass restrictions. Native Windows, PAD and live execution remain NOT_RUN.

Start with docs/INSTALLATION.md. Paste the five complete PAD pages from pad/ in this order: WorkbookReader, LibraryLookupEngine, DispatchRequest, ReportEngine, MAIN (into Main). The source folder is provided for inspection; the PAD pages embed the required runtime code. Templates are the supplied synthetic examples. No separate API credentials are needed.

Use only a company-approved transfer channel and an authorized test tenant. Native PAD, Windows PowerShell 5.1, and live SmartRecruiters execution remain unvalidated. Internal endpoints are still used and require authorization, including for Analyze mode. Start a fresh run; do not resume old checkpoints.

SHA256SUMS.json covers the files in this reduced transfer copy. Some retained original documentation refers to development or test files that are available only in the full release. This is not a native PAD import package.
