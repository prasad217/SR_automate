# SmartRecruiters Universal Configuration Automation v1.1.4 — Office transfer

This is a reduced transfer copy of the combined v1.1.4 release, not a new version. Runtime/source/template files are unchanged; the PAD clipboard serialization has received a compatibility update. Historical folders, evidence captures and matrices, prior execution reports and test outputs are omitted. The full release remains the authoritative development package.

> **If the new System diagnostic still shows Unknown action:** use the [native PowerShell action repair guide](pad/native_repair/README.md) instead of repeatedly pasting unsupported action identifiers. The native action availability and clipboard schema must be confirmed on the installed PAD build. All four complete PowerShell editor inputs are supplied.

## PAD clipboard compatibility update

The current five files directly under `pad/` use `System.RunPowershellScript` (four actions across WorkbookReader, DispatchRequest and ReportEngine). The previous `Scripting.RunPowershellScript` identifiers failed with Unknown action in the reported designer. Microsoft documents the underlying action in the System module; a published Power Platform community clipboard example confirms the exact System identifier and ScriptOutput/ScriptError parameters. See https://learn.microsoft.com/en-us/troubleshoot/power-platform/power-automate/desktop-flows/failed-to-run-powershell-script-error and https://community.powerplatform.com/forums/thread/details/?threadid=b0d432a6-f424-4d25-acd2-135383278f22.

First paste `pad/diagnostics/04_SystemPowerShell.txt` into an empty regular desktop flow. Confirm that the designer recognizes Run PowerShell script and run the harmless probe. It should produce `PAD_PASTE_OK` with no script error. Then use the five current pages directly under `pad/`. Existing imported flows can replace only the three affected pages; do not duplicate actions. The old `legacy_action/` folder and probes 02/03 are historical failed candidates, not installation options. If the System probe fails, use the native repair guide and obtain the actual copied action schema from the installed designer. Do not bypass restrictions or run a flow with unresolved designer errors.

Only the action identifier was changed in the existing runtime pages; script bodies, variable names, escaping and repository metadata remain byte-for-byte unchanged. Native PAD paste and execution are still NOT_RUN on the user's specific build.

Start with docs/INSTALLATION.md. Paste the five complete PAD pages from pad/ in this order: WorkbookReader, LibraryLookupEngine, DispatchRequest, ReportEngine, MAIN (into Main). The source folder is provided for inspection; the PAD pages embed the required runtime code. Templates are the supplied synthetic examples. No separate API credentials are needed.

Use only a company-approved transfer channel and an authorized test tenant. Native PAD, Windows PowerShell 5.1, and live SmartRecruiters execution remain unvalidated. Internal endpoints are still used and require authorization, including for Analyze mode. Start a fresh run; do not resume old checkpoints.

SHA256SUMS.json covers the files in this reduced transfer copy. Some retained original documentation refers to development or test files that are available only in the full release. This is not a native PAD import package.
