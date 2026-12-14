# PAD selector audit

Source: Joe Green, PAD Robin Action KB, CC BY 4.0, 3.5.1, build 2.74.00215.26322, source blob 21d46e2de471c667017a8b11c1c23ef9cea2d4ed. https://github.com/JoeG592/pad-robin-action-kb

All 13 named action occurrences in the current five pages resolve to published action IDs after the four PowerShell selector corrections. The supplied serialized parameter names and output names exist in the matching reference records. This is a static name check, not execution or proof that every required value/default is accepted on a particular build. Chrome AttachToChromeByUrl has additional fields TargetDesktop, CommunicationMode, MatchMode in the reference; the existing imported Main page omits them. They were deliberately left unchanged because the reported blocker is PowerShell and the native local desktop target/defaults remain unverified. Validate the native Chrome action separately before Analyze. Do not assume that reference placeholder desktop values are appropriate.

PowerShell scripts, escaping and variable names are unchanged; reversing the selector replacement reproduces the previous files exactly. Native acceptance: NOT_RUN.

| Page | Action | Input names | Output names |
| --- | --- | --- | --- |
| MAIN | WebAutomation.LaunchChrome.AttachToChromeByUrl | TabUrl, AttachTimeout | BrowserInstance |
| MAIN | WebAutomation.GoToWebPage.GoToWebPage | BrowserInstance, Url, WaitForPageToLoadTimeout |  |
| MAIN | Display.ShowMessageDialog.ShowMessage | Title, Message, Icon, Buttons, DefaultButton, IsTopMost | ButtonPressed |
| WorkbookReader | Scripting.RunPowershellScript.RunScript | Script | ScriptOutput, ScriptError |
| WorkbookReader | Variables.ConvertJsonToCustomObject | Json | CustomObject |
| LibraryLookupEngine | WebAutomation.ExecuteJavascript | BrowserInstance, Javascript | Result |
| DispatchRequest | Scripting.RunPowershellScript.RunScript | Script | ScriptOutput, ScriptError |
| DispatchRequest | WebAutomation.ExecuteJavascript | BrowserInstance, Javascript | Result |
| DispatchRequest | Variables.ConvertJsonToCustomObject | Json | CustomObject |
| DispatchRequest | Scripting.RunPowershellScript.RunScript | Script | ScriptOutput, ScriptError |
| DispatchRequest | Variables.ConvertJsonToCustomObject | Json | CustomObject |
| ReportEngine | Scripting.RunPowershellScript.RunScript | Script | ScriptOutput, ScriptError |
| ReportEngine | Variables.ConvertJsonToCustomObject | Json | CustomObject |
