# SmartRecruiters Universal Configuration Automation v1.1.4 — Office transfer

This is a reduced transfer copy of the combined v1.1.4 release, not a new version. Runtime/source/template files are unchanged; the PAD clipboard serialization has received a compatibility update. Historical folders, evidence captures and matrices, prior execution reports and test outputs are omitted. The full release remains the authoritative development package.

> **If PAD shows Unknown action / RunPowershellScript wasn't found:** use the [native PowerShell action repair guide](pad/native_repair/README.md) instead of repeatedly pasting unsupported action identifiers. The native action availability and clipboard schema must be confirmed on the installed PAD build. All four complete PowerShell editor inputs are supplied.

## PAD clipboard compatibility update

The five files directly under `pad/` now use the qualified PowerShell action identifier, escaped string-literal quotes, Windows CRLF and an empty clipboard repository footer. The same five pages with the legacy PowerShell identifier are in `pad/legacy_action/`. Engine source and configuration logic are unchanged. This is a static compatibility candidate; native PAD paste and Windows execution are NOT_RUN.

In a new regular (not Power Fx-enabled) desktop flow, paste `pad/diagnostics/01_SetVariable.txt` first, then separately paste `02_QualifiedPowerShell.txt` from that folder. If the qualified probe is rejected, try `03_LegacyPowerShell.txt`. Use the corresponding complete five-page variant exclusively. If any page fails, stop and collect the installed PAD version, page name, error screenshot, and native copied action text from a harmless PowerShell action. Do not run an incomplete flow.

Start with docs/INSTALLATION.md. Paste the five complete PAD pages from pad/ in this order: WorkbookReader, LibraryLookupEngine, DispatchRequest, ReportEngine, MAIN (into Main). The source folder is provided for inspection; the PAD pages embed the required runtime code. Templates are the supplied synthetic examples. No separate API credentials are needed.

Use only a company-approved transfer channel and an authorized test tenant. Native PAD, Windows PowerShell 5.1, and live SmartRecruiters execution remain unvalidated. Internal endpoints are still used and require authorization, including for Analyze mode. Start a fresh run; do not resume old checkpoints.

SHA256SUMS.json covers the files in this reduced transfer copy. Some retained original documentation refers to development or test files that are available only in the full release. This is not a native PAD import package.
