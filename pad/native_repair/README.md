# Native PAD PowerShell action repair — v1.1.4

The reported designer error is `Module 'Scripting' or action 'RunPowershellScript' wasn't found`. A pasted action is shown as Unknown action. Its missing outputs cause dependent variable errors. This does not establish a PowerShell runtime failure. The exact action identifier and availability on the installed PAD build have not yet been verified. The current main/legacy clipboard pages remain compatibility candidates, not a validated native import.

## 1. Test the installed native action first

In a separate empty regular desktop flow (not Power Fx), use the Actions search for **Run PowerShell script** and drag the native action onto the canvas. Open `00_Native_PowerShell_Probe.txt` using Raw and paste its single line into the action's **PowerShell code** editor, not the action canvas. Save and run this harmless probe. It should return `PAD_PASTE_OK` with no script error. If the action is absent, unavailable, or blocked by company policy, stop and contact the approved PAD administrator; do not bypass restrictions. Do not run the SmartRecruiters flow until the native probe and the designer checks pass.

After the native probe is added, select just that action on the canvas, Ctrl+C, paste into Notepad and preserve the exported clipboard text. This contains the exact identifier and parameter names for the installed build and no tenant information. Share it with the developer to make a one-paste version specific to that PAD build.

## 2. Repair the four Unknown actions in the imported flow

Back up the flow first. Do not run it while any errors remain. Keep the five existing subflows and all recognized actions. Insert the native **Run PowerShell script** action in the same position as each Unknown action, open the corresponding file below using Raw, copy its entire contents into the native action's PowerShell code editor, and set the produced output variable names exactly as shown. Delete only the replaced Unknown action. Enable the error output if the designer offers that setting. If a variable name is already present, bind to the same flow variable rather than accepting a new numbered name.

| Subflow | Original position | Full editor script | Script output | Script error |
| --- | --- | --- | --- | --- |
| WorkbookReader | First action | [01_WorkbookReader_BootJson.txt](01_WorkbookReader_BootJson.txt) | BootJson | ScriptError |
| DispatchRequest | After the initial two Set variable actions, before the first If ScriptError | [02_DispatchRequest_LeaseStatus.txt](02_DispatchRequest_LeaseStatus.txt) | LeaseStatus | ScriptError |
| DispatchRequest | After the polling loop, before the final If ScriptError | [03_DispatchRequest_ControlJson.txt](03_DispatchRequest_ControlJson.txt) | ControlJson | ScriptError |
| ReportEngine | First action | [04_ReportEngine_ControlJson.txt](04_ReportEngine_ControlJson.txt) | ControlJson | ScriptError |

Do not paste these four code files into the canvas, or execute them directly in a standalone PowerShell terminal. They are complete PAD editor inputs. The literal `%%` sequences are intentional PAD escaping of the PowerShell remainder operator. The `%FrameB64%`, `%ResponseB64%` and `%TickB64%` expressions are intentional PAD variable substitutions; do not replace or remove them. The report script also embeds the existing dashboard. No script guard, approval check, or write restriction is removed.

## 3. Check acceptance

Once the four actions have been replaced, recheck the designer error list. Missing outputs such as BootJson, ControlJson and ScriptError should resolve if the native actions expose those output variables. If other errors remain, capture their exact messages; do not initialize dummy variables or disable error checks merely to clear the error list. Native installation and PowerShell execution remain NOT_RUN for this repository update. No live configuration writes are authorized by this repair guide. Proceed with approved test-tenant Analyze only after zero designer errors and the local probe succeeds.
