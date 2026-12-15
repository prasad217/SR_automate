# Shared Windows PowerShell 5.1 functions. No Python, Node, hosted service or AI runtime.
$ErrorActionPreference = 'Stop'
function ConvertTo-SRB64($Value) { [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -InputObject $Value -Depth 100 -Compress))) }
# Application safety ceiling, not a measured PAD capacity. Local report encoding is unrestricted by this transport policy.
function ConvertTo-SRTransportB64($Value,[int]$MaxChars=50331648) {
    $json=ConvertTo-Json -InputObject $Value -Depth 100 -Compress
    $bytes=[Text.Encoding]::UTF8.GetByteCount($json)
    if((4*[Math]::Ceiling($bytes/3.0)) -gt $MaxChars){throw 'PACKET_TOO_LARGE: PAD transfer exceeds the application safety ceiling. Preserve checkpoint; do not retry a write manually. Use a smaller reviewed batch after resolving the existing run.'}
    return [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($json))
}
function ConvertFrom-SRB64([string]$Value) { if($Value.Length -gt 50331648){throw 'PACKET_TOO_LARGE: received PAD transfer exceeds application safety ceiling. Preserve checkpoint.'}; [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($Value)) | ConvertFrom-Json }
function ConvertTo-SRUtc($Value){if($Value -is [DateTime]){return $Value.ToUniversalTime()};if($Value -is [DateTimeOffset]){return $Value.UtcDateTime};return [DateTimeOffset]::Parse([string]$Value,[Globalization.CultureInfo]::InvariantCulture,[Globalization.DateTimeStyles]::AssumeUniversal).UtcDateTime}
function Write-SRAtomic([string]$Path,[string]$Text) {
    $temp=$Path+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
    try { [IO.File]::WriteAllText($temp,$Text,(New-Object Text.UTF8Encoding($false))); if([IO.File]::Exists($Path)){[IO.File]::Replace($temp,$Path,[System.Management.Automation.Language.NullString]::Value)}else{[IO.File]::Move($temp,$Path)} }
    finally { if([IO.File]::Exists($temp)){[IO.File]::Delete($temp)} }
}
function Add-SRJournal([string]$Directory,$Event) {
    $line=(ConvertTo-Json -InputObject $Event -Depth 100 -Compress)+[Environment]::NewLine
    $bytes=[Text.Encoding]::UTF8.GetBytes($line)
    $stream=New-Object IO.FileStream((Join-Path $Directory 'journal.jsonl'),[IO.FileMode]::Append,[IO.FileAccess]::Write,[IO.FileShare]::Read,4096,[IO.FileOptions]::WriteThrough)
    try{$stream.Write($bytes,0,$bytes.Length);$stream.Flush($true)}finally{$stream.Dispose()}
}
function Set-SRProperty($Object,[string]$Name,$Value){if($Object -is [Collections.IDictionary]){$Object[$Name]=$Value}else{$Object|Add-Member -NotePropertyName $Name -NotePropertyValue $Value -Force}}
function Save-SRContext($Frame){$text=ConvertTo-Json -InputObject $Frame -Depth 100 -Compress;$hash=([BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($text)))).Replace('-','');$file=Join-Path $Frame.runDir ('context-'+$hash+'.json');if(![IO.File]::Exists($file)){Write-SRAtomic $file $text};Set-SRProperty $Frame 'contextFile' $file;Set-SRProperty $Frame 'contextHash' $hash}
function Get-SRCompact($Frame){$out=[ordered]@{bridge=$true};foreach($name in @('version','runId','runDir','phase','settings','cursor','trace','reconcile','approvedFingerprint','startedAt','objectStartedAt','contextFile','contextHash','workerId','resumeConfirmedStop','prerequisiteOutcomes','objectKey')){if($null -ne $Frame.$name){$out[$name]=$Frame.$name}};if($Frame.plan -and $Frame.cursor -lt @($Frame.plan.ops).Count){$out.objectKey=$Frame.plan.ops[$Frame.cursor].key};return $out}
function Save-SRCheckpoint($Frame){if(!$Frame.contextFile){Save-SRContext $Frame};Write-SRAtomic (Join-Path $Frame.runDir 'checkpoint.json') (ConvertTo-Json -InputObject (Get-SRCompact $Frame) -Depth 100 -Compress)}
function Expand-SRContext($Frame){
    if(!$Frame.bridge){return $Frame};if(!$Frame.contextFile -or (Get-FileHash -LiteralPath $Frame.contextFile -Algorithm SHA256).Hash -ne $Frame.contextHash){throw 'Immutable execution context hash differs. Replan; no write.'}
    $full=Get-Content -LiteralPath $Frame.contextFile -Raw -Encoding UTF8|ConvertFrom-Json
    foreach($p in $Frame.PSObject.Properties){if($p.Name -ne 'bridge'){Set-SRProperty $full $p.Name $p.Value}}
    $verified=Join-Path $Frame.runDir 'verified-questions.jsonl';if((Test-Path -LiteralPath $verified) -and $full.inventory){$byId=@{};foreach($q in $full.inventory.questions){$byId[$q.id]=$q};foreach($line in Get-Content -LiteralPath $verified -Encoding UTF8){if($line.Trim()){$q=$line|ConvertFrom-Json;$byId[$q.id]=$q}};$full.inventory.questions=@($byId.Values)}
    $journal=Join-Path $Frame.runDir 'journal.jsonl';if((Test-Path -LiteralPath $journal) -and $full.inventory){$map=@{};foreach($q in $full.inventory.questions){$map[$q.id]=$q};foreach($line in Get-Content -LiteralPath $journal -Encoding UTF8){if(!$line.Trim()){continue};$event=$line|ConvertFrom-Json;if($event.event -eq 'OUTCOME' -and $event.outcome.record -and $event.outcome.status -in @('CREATED_VERIFIED','UPDATED_VERIFIED','RECONCILED_VERIFIED') -and $event.outcome.module -in @('screening_questions','job_specific_questions')){$map[$event.outcome.record.id]=$event.outcome.record}};$full.inventory.questions=@($map.Values)}
    return $full
}
function Read-SRXml($Zip,[string]$Part) {
    $entry=$Zip.GetEntry($Part);if(!$entry){throw "Missing workbook XML part: $Part"}
    $stream=$entry.Open();$reader=$null
    try{$settings=New-Object Xml.XmlReaderSettings;$settings.DtdProcessing=[Xml.DtdProcessing]::Prohibit;$settings.XmlResolver=$null;$reader=[Xml.XmlReader]::Create($stream,$settings);$doc=New-Object Xml.XmlDocument;$doc.XmlResolver=$null;$doc.Load($reader);return ,$doc}
    finally{if($reader){$reader.Dispose()};$stream.Dispose()}
}
function Get-SRText($Node) { (@($Node.SelectNodes(".//*[local-name()='t' and not(ancestor::*[local-name()='rPh'])]"))|ForEach-Object{$_.InnerText}) -join '' }
function Resolve-SRFill($Fill,$Theme,[bool]$Conditional) {
    $result=@{rgb=$null;source='none';effectiveKnown=(!$Conditional)}
    if(!$Fill){return $result};[xml]$xml=$Fill;$pattern=$xml.SelectSingleNode("//*[local-name()='patternFill']")
    if(!$pattern -or $pattern.GetAttribute('patternType') -ne 'solid'){return $result}
    $color=$pattern.SelectSingleNode("./*[local-name()='fgColor']");if(!$color){return $result};$rgb=''
    if($color.HasAttribute('rgb')){$rgb=$color.GetAttribute('rgb');$result.source='direct'}
    elseif($color.HasAttribute('indexed')){$index=[int]$color.GetAttribute('indexed');$palette=@('000000','FFFFFF','FF0000','00FF00','0000FF','FFFF00','FF00FF','00FFFF','000000','FFFFFF');if($index -lt $palette.Count){$rgb=$palette[$index]};$result.source='indexed'}
    elseif($color.HasAttribute('theme')){$index=[int]$color.GetAttribute('theme');if($index -lt $Theme.Count){$rgb=$Theme[$index]};$result.source='theme'}
    if($rgb.Length -eq 8){$rgb=$rgb.Substring(2)}
    if($rgb -match '^[a-fA-F0-9]{6}$'){
        $tint=0.0;if($color.HasAttribute('tint')){$tint=[double]::Parse($color.GetAttribute('tint'),[Globalization.CultureInfo]::InvariantCulture)}
        $channels=@();for($i=0;$i -lt 6;$i+=2){$n=[Convert]::ToInt32($rgb.Substring($i,2),16);$v=if($tint -lt 0){$n*(1+$tint)}else{$n*(1-$tint)+255*$tint};$channels+=([Math]::Max(0,[Math]::Min(255,[Math]::Round($v)))).ToString('X2')}
        $result.rgb=$channels -join ''
    }else{$result.effectiveKnown=$false}
    return $result
}
function Read-SRWorkbook([string]$WorkbookPath) {
    $watch=[Diagnostics.Stopwatch]::StartNew()
    if(!(Test-Path -LiteralPath $WorkbookPath -PathType Leaf)){throw 'Select a saved local workbook.'}
    if([IO.Path]::GetExtension($WorkbookPath) -notin @('.xlsx','.xlsm')){throw 'Only XLSX and XLSM files are supported.'}
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip=[IO.Compression.ZipFile]::OpenRead($WorkbookPath)
    try{
        $expanded=($zip.Entries|Measure-Object Length -Sum).Sum
        if($expanded -gt 268435456){throw 'Workbook expanded XML exceeds the 256 MB processing safety boundary.'}
        $wb=Read-SRXml $zip 'xl/workbook.xml';$date1904=$false;$wbPr=$wb.SelectSingleNode("//*[local-name()='workbookPr']");if($wbPr){$date1904=$wbPr.GetAttribute('date1904') -in @('1','true')};$rels=Read-SRXml $zip 'xl/_rels/workbook.xml.rels';$targets=@{}
        foreach($r in $rels.SelectNodes("//*[local-name()='Relationship']")){if($r.GetAttribute('TargetMode') -ne 'External'){$targets[$r.GetAttribute('Id')]=$r.GetAttribute('Target')}}
        $shared=New-Object 'System.Collections.Generic.List[string]'
        if($zip.GetEntry('xl/sharedStrings.xml')){foreach($s in (Read-SRXml $zip 'xl/sharedStrings.xml').SelectNodes("//*[local-name()='si']")){$shared.Add((Get-SRText $s))}}
        $fills=@();$xfs=@();$formats=@{};$theme=@()
        if($zip.GetEntry('xl/theme/theme1.xml')){foreach($c in (Read-SRXml $zip 'xl/theme/theme1.xml').SelectNodes("//*[local-name()='clrScheme']/*")){$n=$c.FirstChild;$theme+=if($n.HasAttribute('lastClr')){$n.GetAttribute('lastClr')}else{$n.GetAttribute('val')}}}
        if($zip.GetEntry('xl/styles.xml')){
            $styles=Read-SRXml $zip 'xl/styles.xml'
            foreach($f in $styles.SelectNodes("//*[local-name()='fills']/*")){$fills+= $f.OuterXml}
            foreach($f in $styles.SelectNodes("//*[local-name()='cellXfs']/*")){$xfs+= @{fillId=[int]$f.GetAttribute('fillId');numFmtId=[int]$f.GetAttribute('numFmtId') }}
            foreach($f in $styles.SelectNodes("//*[local-name()='numFmts']/*")){$formats[[int]$f.GetAttribute('numFmtId')]=$f.GetAttribute('formatCode')}
        }
        $sheets=New-Object 'System.Collections.Generic.List[object]'
        foreach($sh in $wb.SelectNodes("//*[local-name()='sheets']/*[local-name()='sheet']")){
            $name=$sh.GetAttribute('name');$state=$sh.GetAttribute('state');if(!$state){$state='visible'}
            $id=($sh.Attributes|Where-Object{$_.LocalName -eq 'id'}|Select-Object -First 1).Value
            $target=$targets[$id];if(!$target){throw 'Workbook worksheet relationship is missing.'}
            $part=([Uri]::new([Uri]'https://local.invalid/xl/workbook.xml',$target)).AbsolutePath.TrimStart('/')
            if($part -notmatch '^xl/worksheets/'){continue}
            if($state -ne 'visible'){$sheets.Add(@{name=$name;state=$state;rows=@();merges=@()});continue}
            $doc=Read-SRXml $zip $part;$columns=@($doc.SelectNodes("//*[local-name()='cols']/*"));$hasConditional=($doc.SelectNodes("//*[local-name()='conditionalFormatting']").Count -gt 0);$rows=New-Object 'System.Collections.Generic.List[object]'
            foreach($row in $doc.SelectNodes("//*[local-name()='sheetData']/*[local-name()='row']")){
                $cells=[ordered]@{}
                foreach($c in $row.SelectNodes("./*[local-name()='c']")){
                    $ref=$c.GetAttribute('r');if($ref -notmatch '^([A-Z]+)[0-9]+$'){throw 'Invalid cell reference.'};$col=$Matches[1]
                    $t=$c.GetAttribute('t');$node=$c.SelectSingleNode("./*[local-name()='v']");$value=if($node){$node.InnerText}else{''};$original=$value
                    if($t -eq 's' -and $value -ne ''){if([int]$value -ge $shared.Count){throw 'Shared string index is invalid.'};$value=$shared[[int]$value];$original=$value}
                    elseif($t -eq 'inlineStr'){$value=Get-SRText $c;$original=$value}
                    elseif($t -eq 'b'){$value=($value -eq '1');$original=$value}
                    $style=0;if($c.HasAttribute('s')){$style=[int]$c.GetAttribute('s')}elseif($row.HasAttribute('s')){$style=[int]$row.GetAttribute('s')}else{foreach($column in $columns){ $letters=$col.ToCharArray();$ci=0;foreach($ch in $letters){$ci=$ci*26+[int]$ch-64};if($ci -ge [int]$column.GetAttribute('min') -and $ci -le [int]$column.GetAttribute('max') -and $column.HasAttribute('style')){$style=[int]$column.GetAttribute('style')}}}
                    $fill='';$numberFormat=''
                    if($style -lt $xfs.Count){$xf=$xfs[$style];if($xf.fillId -lt $fills.Count){$fill=$fills[$xf.fillId]};$numberFormat=$formats[$xf.numFmtId]}
                    if((!$t -or $t -eq 'n') -and $value -match '^\d+$' -and $numberFormat -match '^0+$'){$value=$value.PadLeft($numberFormat.Length,'0')}
                    $formula=$c.SelectSingleNode("./*[local-name()='f']")
                    $conditional=$hasConditional
                    $dateValue=$null;if((!$t -or $t -eq 'n') -and $original -and (($style -lt $xfs.Count -and $xfs[$style].numFmtId -in @(14,15,16,17,18,19,20,21,22,45,46,47)) -or $numberFormat -match '(?i)[yd]')){try{$serial=[double]::Parse($original,[Globalization.CultureInfo]::InvariantCulture);if($date1904){$serial+=1462};$dateValue=[DateTime]::FromOADate($serial).ToString('o')}catch{}}
                    $cells[$col]=@{value=$value;raw=$original;type=$t;style=$style;fill=$fill;fillInfo=(Resolve-SRFill $fill $theme $conditional);numberFormat=$numberFormat;dateValue=$dateValue;formula=if($formula){$formula.InnerText}else{$null};cachedResultAvailable=($null -ne $node);precisionRisk=((!$t -or $t -eq 'n') -and $original -match '(?i)e[+-]?\d|^\d{16,}$')}
                }
                $rows.Add(@{r=[int]$row.GetAttribute('r');hidden=($row.GetAttribute('hidden') -eq '1');cells=$cells})
            }
            $merges=@($doc.SelectNodes("//*[local-name()='mergeCells']/*")|ForEach-Object{$_.GetAttribute('ref')})
            $sheets.Add(@{name=$name;state=$state;rows=$rows.ToArray();merges=$merges;conditionalFormattingPresent=($doc.SelectNodes("//*[local-name()='conditionalFormatting']").Count -gt 0)})
        }
    }finally{$zip.Dispose()}
    $fileHash=(Get-FileHash -LiteralPath $WorkbookPath -Algorithm SHA256).Hash.ToLowerInvariant();$watch.Stop()
    return @{path=$WorkbookPath;fingerprint=$fileHash;sheets=$sheets.ToArray();parseMilliseconds=$watch.Elapsed.TotalMilliseconds;macrosExecuted=$false}
}
function Get-SRDetectedModules($Book) {
    $detected=New-Object 'System.Collections.Generic.HashSet[string]'
    foreach($sheet in $Book.sheets){if($sheet.state -ne 'visible'){continue};$previous=@{};foreach($row in $sheet.rows){
        $headers=@($row.cells.Values|ForEach-Object{([string]$_.value).Normalize([Text.NormalizationForm]::FormKC).ToLowerInvariant() -replace '[^\p{L}\p{Nd}]',''})
        foreach($column in $row.cells.Keys){if($previous.Contains($column)){$headers+=(([string]$previous[$column].value+' '+[string]$row.cells[$column].value).Normalize([Text.NormalizationForm]::FormKC).ToLowerInvariant() -replace '[^\p{L}\p{Nd}]','')}};$previous=$row.cells
        if(@($headers|Where-Object{$_ -in @('setname','questionsetname','screeningquestionsetname')}).Count){[void]$detected.Add('question_sets')}
        if(@($headers|Where-Object{$_ -in @('questiontype','fieldtype')}).Count -and @($headers|Where-Object{$_ -in @('questionname','questiontitle','screeningquestionname','technicalname')}).Count -and !@($headers|Where-Object{$_ -in @('setname','questionsetname','screeningquestionsetname')}).Count){
            if($sheet.name -match '(?i)job.?specific'){[void]$detected.Add('job_specific_questions')}
            elseif($sheet.name -match '(?i)screening.?question'){[void]$detected.Add('screening_questions')}
            else {[void]$detected.Add('screening_questions');[void]$detected.Add('job_specific_questions')}
        }
    }}
    return ,@($detected)
}
# Keep interactive prompts visible on the attended Windows desktop. Never auto-approve.
function New-SRDialogOwner {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    $owner=New-Object Windows.Forms.Form
    try {
        $owner.Text='SmartRecruiters - input required'
        $owner.Size=New-Object Drawing.Size(420,110)
        $owner.StartPosition='CenterScreen'
        $owner.TopMost=$true
        $owner.ShowInTaskbar=$true
        $owner.FormBorderStyle='FixedDialog'
        $owner.ControlBox=$false
        $label=New-Object Windows.Forms.Label
        $label.Text='Respond to the SmartRecruiters dialog to continue.'
        $label.SetBounds(12,12,390,48)
        $owner.Controls.Add($label)
        $owner.Show()
        $owner.Activate()
        return $owner
    } catch { $owner.Dispose();throw }
}
function Show-SRForegroundMessage([string]$Message,[string]$Title,[string]$Buttons) {
    $owner=New-SRDialogOwner
    try {
        return [Windows.Forms.MessageBox]::Show($owner,$Message,$Title,([Windows.Forms.MessageBoxButtons]$Buttons),[Windows.Forms.MessageBoxIcon]::Question,[Windows.Forms.MessageBoxDefaultButton]::Button2)
    } finally { $owner.Dispose() }
}
function Show-SRForegroundFile($Picker) {
    $owner=New-SRDialogOwner
    try { return $Picker.ShowDialog($owner) }
    finally { $owner.Dispose() }
}
function Show-SRTenantIdentifier {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    $dialog=New-Object Windows.Forms.Form
    try {
        $dialog.Text='SmartRecruiters - enter test tenant ID'
        $dialog.ClientSize=New-Object Drawing.Size(570,225)
        $dialog.StartPosition='CenterScreen'
        $dialog.TopMost=$true
        $dialog.ShowInTaskbar=$true
        $dialog.FormBorderStyle='FixedDialog'
        $dialog.MaximizeBox=$false
        $dialog.MinimizeBox=$false
        $dialog.AutoScaleMode='Font'
        $label=New-Object Windows.Forms.Label
        $label.Text='Enter the exact identifier in parentheses in your approved SmartRecruiters Test / Demo / Sandbox browser banner. Enter only the identifier, without parentheses. This is not an API key or password.'
        $label.SetBounds(16,12,538,68)
        $dialog.Controls.Add($label)
        $inputBox=New-Object Windows.Forms.TextBox
        $inputBox.SetBounds(16,85,538,26)
        $dialog.Controls.Add($inputBox)
        $validation=New-Object Windows.Forms.Label
        $validation.SetBounds(16,118,538,45)
        $dialog.Controls.Add($validation)
        $ok=New-Object Windows.Forms.Button
        $ok.Text='Continue'
        $ok.SetBounds(350,178,95,30)
        $ok.DialogResult='OK'
        $dialog.Controls.Add($ok)
        $dialog.AcceptButton=$ok
        $cancel=New-Object Windows.Forms.Button
        $cancel.Text='Cancel'
        $cancel.SetBounds(459,178,95,30)
        $cancel.DialogResult='Cancel'
        $dialog.Controls.Add($cancel)
        $dialog.CancelButton=$cancel
        $dialog.ActiveControl=$inputBox
        $dialog.Add_Shown({param($sender,$eventArgs) $sender.Activate()})
        while($true){
            $dialog.DialogResult='None'
            if($dialog.ShowDialog() -ne 'OK'){return $null}
            $candidate=$inputBox.Text.Trim()
            if($candidate -match '^[a-zA-Z0-9_-]{3,100}$'){return $candidate}
            $validation.Text='Required: 3-100 letters, numbers, underscores or hyphens. Correct the value or cancel.'
            $validation.ForeColor=[Drawing.Color]::Firebrick
            $inputBox.SelectAll()
        }
    } finally { $dialog.Dispose() }
}
function Show-SRSettings($Book,[string]$TenantId) {
    if($TenantId -notmatch '^[a-zA-Z0-9_-]{3,100}$'){throw 'Enter the exact approved test tenant identifier.'}
    Add-Type -AssemblyName System.Windows.Forms;Add-Type -AssemblyName System.Drawing
    $f=New-Object Windows.Forms.Form;$f.Text='SmartRecruiters Universal Configuration';$f.Size=New-Object Drawing.Size(720,590);$f.StartPosition='CenterScreen';$f.TopMost=$true;$f.ShowInTaskbar=$true
    $f.Add_Shown({param($sender,$eventArgs) $sender.Activate()})
    $detected=Get-SRDetectedModules $Book
    $label=New-Object Windows.Forms.Label;$label.Text='Workbook interpreted. Detected modules are selected below. Merged and repeated-row tables are recognized automatically. All writes require batch review.';$label.SetBounds(18,16,670,38);$f.Controls.Add($label)
    $list=New-Object Windows.Forms.CheckedListBox;$list.SetBounds(18,58,325,105)
    $moduleNames=@('screening_questions','job_specific_questions','question_sets');$displayNames=@('Screening Questions','Job-Specific Questions','Question Sets')
    for($i=0;$i -lt $moduleNames.Count;$i++){[void]$list.Items.Add($displayNames[$i],($detected -contains $moduleNames[$i]))};$f.Controls.Add($list)
    $mode=New-Object Windows.Forms.ComboBox;$mode.DropDownStyle='DropDownList';$mode.SetBounds(365,58,280,28);[void]$mode.Items.AddRange(@('Analyze','Create','Update'));$mode.SelectedIndex=0;$f.Controls.Add($mode)
    $tenantLabel=New-Object Windows.Forms.Label;$tenantLabel.Text='Approved test tenant identifier: '+$TenantId;$tenantLabel.SetBounds(18,180,660,50);$f.Controls.Add($tenantLabel)
    $checks=@();$texts=@('I am authorized to use the captured same-origin integration in this test tenant','Include hidden / filtered data rows','Verified workbook policy: blank Diversity means No (Diversity only)')
    for($i=0;$i -lt $texts.Count;$i++){$c=New-Object Windows.Forms.CheckBox;$c.Text=$texts[$i];$c.SetBounds(18,(252+$i*35),670,28);$f.Controls.Add($c);$checks+=$c}
    $checks[2].Visible=$false;$colorPolicy=New-Object Windows.Forms.ComboBox;$colorPolicy.DropDownStyle='DropDownList';$colorPolicy.SetBounds(18,322,650,28);[void]$colorPolicy.Items.AddRange(@('Diversity: explicit Yes/No','Verified Diversity policy: blank means No','Verified Diversity policy: black-filled blank means No'));$colorPolicy.SelectedIndex=0;$f.Controls.Add($colorPolicy)
    $discovery=New-Object Windows.Forms.ComboBox;$discovery.DropDownStyle='DropDownList';$discovery.SetBounds(365,105,280,28);[void]$discovery.Items.AddRange(@('AUTO','FULL','TARGETED'));$discovery.SelectedIndex=0;$f.Controls.Add($discovery)
    $notice=New-Object Windows.Forms.Label;$notice.Text='Use the manually signed-in test browser. Update mode preserves omitted Question Set assignments. No credentials are requested or stored. Review ambiguous values before execution.';$notice.SetBounds(18,400,670,60);$f.Controls.Add($notice)
    $ok=New-Object Windows.Forms.Button;$ok.Text='Analyze workbook';$ok.SetBounds(400,480,150,32);$ok.DialogResult='OK';$f.Controls.Add($ok);$f.AcceptButton=$ok
    $cancel=New-Object Windows.Forms.Button;$cancel.Text='Cancel';$cancel.SetBounds(560,480,100,32);$cancel.DialogResult='Cancel';$f.Controls.Add($cancel)
    if($f.ShowDialog() -ne 'OK'){return $null}
    $names=@('screening_questions','job_specific_questions','question_sets');$modules=@();foreach($i in $list.CheckedIndices){$modules+=$names[$i]};if(!$modules.Count){throw 'Select at least one module.'}
    return @{modules=$modules;mode=[string]$mode.SelectedItem;tenantId=$TenantId;internalApproved=$checks[0].Checked;discoveryMode=[string]$discovery.SelectedItem;policy=@{includeHiddenRows=$checks[1].Checked;diversityBlankNo=($colorPolicy.SelectedIndex -eq 1);diversityColorPolicy=if($colorPolicy.SelectedIndex -eq 2){'BLACK_BLANK_NO'}else{'STRICT'}}}
}
function Reset-SRResumeTrace($Frame){if($Frame.phase -ne 'EXECUTE'){return};if(@($Frame.trace|Where-Object{$_.request.write}).Count){Set-SRProperty $Frame 'reconcile' $true};Set-SRProperty $Frame 'trace' @()}
function Invoke-SRBootstrap {
    Add-Type -AssemblyName System.Windows.Forms
    $choice=(Show-SRForegroundMessage 'Resume an existing run? Choose No to select a new implementation workbook.' 'SmartRecruiters run' 'YesNoCancel')
    if($choice -eq 'Cancel'){return @{status='CANCELLED'}}
    if($choice -eq 'Yes'){
        $picker=New-Object Windows.Forms.OpenFileDialog;$picker.Title='Select checkpoint.json from the existing run';$picker.Filter='Run checkpoint|checkpoint.json'
        if((Show-SRForegroundFile $picker) -ne 'OK'){return @{status='CANCELLED'}}
        $frame=Get-Content -LiteralPath $picker.FileName -Raw -Encoding UTF8|ConvertFrom-Json
        if(@($frame.settings.modules|Where-Object{$_ -notin @('screening_questions','job_specific_questions','question_sets')}).Count){throw 'This checkpoint contains a module outside the current product scope. Use the preserved historical runtime.'}
        if($frame.version -ne '1.1.4'){throw 'Checkpoint runtime version differs.'}
        if($frame.phase -eq 'COMPLETE'){throw 'This run is already complete. Its reports remain available.'}
        $frame.runDir=[IO.Path]::GetDirectoryName($picker.FileName)
        Set-SRProperty $frame 'workerId' ([Guid]::NewGuid().ToString('N'))
        if($frame.phase -eq 'EXECUTE'){if((Show-SRForegroundMessage 'Confirm the previous PAD execution has stopped. Active worker leases cannot be taken over; wait 120 seconds after prior activity.' 'Resume ownership' 'YesNo') -ne 'Yes'){return @{status='CANCELLED'}};Set-SRProperty $frame 'resumeConfirmedStop' $true;Enter-SRTenantLock $frame}
        Reset-SRResumeTrace $frame
        Add-SRJournal $frame.runDir @{at=[DateTime]::UtcNow.ToString('o');event='RESUME';cursor=$frame.cursor;reconcile=$frame.reconcile}
        return @{status='READY';frameB64=(ConvertTo-SRTransportB64 (Get-SRCompact $frame))}
    }
    $picker=New-Object Windows.Forms.OpenFileDialog;$picker.Title='Select implementation workbook';$picker.Filter='Excel workbooks|*.xlsx;*.xlsm'
    if((Show-SRForegroundFile $picker) -ne 'OK'){return @{status='CANCELLED'}}
    $book=Read-SRWorkbook $picker.FileName
    $tenantId=Show-SRTenantIdentifier;if(!$tenantId){return @{status='CANCELLED'}}
    $settings=Show-SRSettings $book $tenantId;if(!$settings){return @{status='CANCELLED'}}
    $runId=[DateTime]::Now.ToString('yyyyMMdd_HHmmss')+'_'+[Guid]::NewGuid().ToString('N').Substring(0,8)
    $runDir=Join-Path $env:LOCALAPPDATA ('SR_Universal\Runs\'+$runId);[void][IO.Directory]::CreateDirectory($runDir)
    $frame=@{version='1.1.4';runId=$runId;runDir=$runDir;phase='DISCOVER';settings=$settings;workbook=$book;trace=@();cursor=0;reconcile=$false;approvedFingerprint='';startedAt=[DateTime]::UtcNow.ToString('o')}
    Save-SRCheckpoint $frame
    Add-SRJournal $runDir @{at=[DateTime]::UtcNow.ToString('o');event='RUN_STARTED';workbookHash=$book.fingerprint;settings=$settings}
    return @{status='READY';frameB64=(ConvertTo-SRTransportB64 (Get-SRCompact $frame))}
}
function Merge-SROutcome($Record,$Outcome){foreach($name in @('status','code','message','recordId','elapsedMs','details','creationStatus','verificationStatus','activationStatus','action')){if($null -ne $Outcome.$name){Set-SRProperty $Record $name $Outcome.$name}}}
function Get-SRSummary($Records){
    $s=[ordered]@{created=0;updated=0;alreadyExisting=0;duplicatesSkipped=0;conflicts=0;validationFailures=0;activationFailures=0;unresolved=0;fullyVerified=0;redundantAssignmentsDeduplicated=0}
    foreach($r in $Records){if($r.details.creationStatus -eq 'CREATED' -or $r.status -eq 'CREATED_VERIFIED'){$s.created++};if($r.status -eq 'UPDATED_VERIFIED'){$s.updated++};if($r.status -eq 'EXISTING_VERIFIED'){$s.alreadyExisting++};if($r.status -eq 'DUPLICATE_SKIPPED'){$s.duplicatesSkipped++};if($r.status -eq 'CONFLICT'){$s.conflicts++};if($r.status -in @('REVIEW_REQUIRED','VALIDATION_FAILED','FAILED_PRE_SAVE')){$s.validationFailures++};if($r.status -eq 'ACTIVATION_FAILED'){$s.activationFailures++};if($r.status -eq 'WRITE_UNCONFIRMED'){$s.unresolved++};if($r.status -in @('CREATED_VERIFIED','UPDATED_VERIFIED','EXISTING_VERIFIED','RECONCILED_VERIFIED')){$s.fullyVerified++};$s.redundantAssignmentsDeduplicated+=@($r.details.notices|Where-Object{$_}).Count}
    return $s
}
function Get-SRErrorRows($Records){
    $rows=New-Object 'System.Collections.Generic.List[object]'
    foreach($r in $Records){$d=$r.details;if($r.status -in @('DUPLICATE_SKIPPED','CONFLICT','REVIEW_REQUIRED','VALIDATION_FAILED','FAILED_PRE_SAVE','CREATED_INACTIVE','ACTIVATION_FAILED','WRITE_UNCONFIRMED','TEXT_VERIFIED')){$rows.Add([pscustomobject]@{severity='ERROR';workbook=$d.workbook;worksheet=if($d.worksheet){$d.worksheet}else{$r.source.sheet};sourceRow=if($d.sourceRow){$d.sourceRow}else{$r.source.row};questionSetName=$d.questionSetName;name=$r.name;systemId=if($r.recordId){$r.recordId}else{$d.existingSystemId};jobAdType=$d.jobAdType;organization=$d.organization;questionTitle=$d.questionTitle;questionId=$d.questionId;questions=$d.questions;errorCategory=$r.code;reason=$r.message;conflictingConfiguration=$d.conflictingConfiguration;conflictingAssignment=$d.conflictingAssignment;proposedAttributes=$d.proposedAttributes;action=$d.action;suggestedCorrection=$d.suggestedCorrection;creationStatus=$d.creationStatus;verificationStatus=$d.verificationStatus;activationStatus=$d.activationStatus})};foreach($n in @($d.notices|Where-Object{$_})){$rows.Add([pscustomobject]@{severity='INFO';workbook=$d.workbook;worksheet=$n.source.sheet;sourceRow=$n.source.row;questionSetName=$d.questionSetName;name=$r.name;systemId=$r.recordId;jobAdType=$d.jobAdType;organization=$d.organization;questionTitle=$n.questionTitle;questionId=$n.questionId;errorCategory=$n.category;reason=$n.message;action=$n.action;retainedSource=$n.retainedSource;suggestedCorrection='Keep one exact assignment row when reprocessing.';creationStatus=$d.creationStatus;verificationStatus=$d.verificationStatus;activationStatus=$d.activationStatus})}}
    return $rows.ToArray()
}
function Export-SRSafeCsv($Rows){
    $rowsArray=@($Rows|Where-Object{$null -ne $_});if(!$rowsArray.Count){return '"status"'+[Environment]::NewLine+'"NO_ERRORS"'}
    $columns=New-Object 'System.Collections.Generic.List[string]';$seen=New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    foreach($row in $rowsArray){foreach($prop in $row.PSObject.Properties){if($seen.Add($prop.Name)){$columns.Add($prop.Name)}}}
    $safeRows=@(foreach($row in $rowsArray){$entry=[ordered]@{};foreach($name in $columns){$prop=$row.PSObject.Properties[$name];$v=if($null -ne $prop){$prop.Value}else{$null};if($null -eq $v){$v=''}elseif($v -isnot [string] -and $v -isnot [ValueType]){$v=ConvertTo-Json -InputObject $v -Depth 50 -Compress};$v=[string]$v;if($v -match '^\s*[=+@-]'){$v="'"+$v};$entry[$name]=$v};[pscustomobject]$entry})
    return (@($safeRows|ConvertTo-Csv -NoTypeInformation) -join [Environment]::NewLine)
}

function Get-SRReport([string]$Directory,$Frame) {
    $file=Join-Path $Directory 'report.json'
    if(Test-Path -LiteralPath $file){$report=Get-Content -LiteralPath $file -Raw -Encoding UTF8|ConvertFrom-Json;$journal=Join-Path $Directory 'journal.jsonl';if(Test-Path -LiteralPath $journal){$byKey=@{};foreach($record in $report.records){$byKey[$record.key]=$record};$stream=[IO.File]::Open($journal,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::ReadWrite);try{$offset=if($report.journalBytes){[long]$report.journalBytes}else{0};[void]$stream.Seek($offset,[IO.SeekOrigin]::Begin);$reader=New-Object IO.StreamReader($stream,[Text.Encoding]::UTF8);while(!$reader.EndOfStream){$line=$reader.ReadLine();if(!$line.Trim()){continue};$event=$line|ConvertFrom-Json;if($event.event -eq 'OUTCOME' -and $byKey.ContainsKey($event.outcome.key)){Merge-SROutcome $byKey[$event.outcome.key] $event.outcome}};Set-SRProperty $report 'journalBytes' $stream.Length}finally{$stream.Dispose()}};return $report}
    if(!$Frame.plan){$Frame=Expand-SRContext $Frame}
    $records=@();foreach($op in $Frame.plan.ops){$records+= [pscustomobject]@{key=$op.key;module=$op.module;name=$op.name;operation=$op.operation;source=$op.object.source;status=if($op.status -eq 'READY'){'PENDING'}else{$op.status};code=$op.code;message=$op.message;recordId='';elapsedMs=0;details=$op.report;original=$op.object.data;normalized=@{type=$op.object.type;inputSize=$op.object.inputSize;selection=$op.object.selection;currency=$op.object.currency;answers=$op.object.answers;diversity=$op.object.diversity;expected=$op.expected}}}
    return [pscustomobject]@{workbook=$Frame.plan.workbookName;runId=$Frame.runId;mode=$Frame.settings.mode;startedAt=$Frame.startedAt;updatedAt=[DateTime]::UtcNow.ToString('o');finishedAt=$null;total=$records.Count;records=$records;issues=$Frame.plan.issues;journalBytes=0}
}
function Write-SRReport($Frame,$Outcome,[string]$DashboardTemplate,[switch]$Final) {
    if(!$Final -and $Frame.cursor % 20 -ne 0 -and !$Outcome.halt -and !$Outcome.code){return}
    $report=Get-SRReport $Frame.runDir $Frame
    if($Outcome){$record=@($report.records|Where-Object{$_.key -eq $Outcome.key});if($record.Count -ne 1){throw 'Outcome identity does not match exactly one report record.'};Merge-SROutcome $record[0] $Outcome}
    Set-SRProperty $report 'summary' (Get-SRSummary $report.records)
    $errorRows=@(Get-SRErrorRows $report.records)
    foreach($issue in @($report.issues|Where-Object{$_.code -in @('DUPLICATE_HEADER','UNRECOGNIZED_WORKSHEET','SET_GROUP_REVIEW','ORPHAN_ANSWERS')})){$errorRows+= [pscustomobject]@{severity='ERROR';workbook=$report.workbook;worksheet=$issue.source.sheet;sourceRow=$issue.source.row;questionSetName='';systemId='';errorCategory=$issue.code;reason=$issue.message;action='SKIP_UNRESOLVED_TABLE_OR_ROW';suggestedCorrection='Correct the indicated table heading/grouping and run Analyze again.'}}
    $report.summary.validationFailures+=@($report.issues|Where-Object{$_.code -in @('DUPLICATE_HEADER','UNRECOGNIZED_WORKSHEET','SET_GROUP_REVIEW','ORPHAN_ANSWERS')}).Count
    Set-SRProperty $report 'errors' $errorRows
    $report.updatedAt=[DateTime]::UtcNow.ToString('o');if($Final){$report.finishedAt=$report.updatedAt}
    Write-SRAtomic (Join-Path $Frame.runDir 'report.json') (ConvertTo-Json -InputObject $report -Depth 100 -Compress)
    if($Final -or ($Frame.cursor % 20 -eq 0) -or $Outcome.halt -or $Outcome.code){
        $rows=@($report.records|ForEach-Object{[pscustomobject]@{module=$_.module;name=$_.name;operation=$_.operation;status=$_.status;code=$_.code;message=$_.message;recordId=$_.recordId;workbook=$_.details.workbook;worksheet=$_.source.sheet;sourceRow=$_.source.row;details=$_.details}})
        Write-SRAtomic (Join-Path $Frame.runDir 'report.csv') (Export-SRSafeCsv $rows)
        Write-SRAtomic (Join-Path $Frame.runDir 'execution.json') (ConvertTo-Json -InputObject $report -Depth 100 -Compress)
        Write-SRAtomic (Join-Path $Frame.runDir 'execution.csv') (Export-SRSafeCsv $rows)
        Write-SRAtomic (Join-Path $Frame.runDir 'errors.json') (ConvertTo-Json -InputObject @($report.errors) -Depth 100 -Compress)
        Write-SRAtomic (Join-Path $Frame.runDir 'errors.csv') (Export-SRSafeCsv @($report.errors))
        $html=$DashboardTemplate.Replace('__SR_DATA_B64__',(ConvertTo-SRB64 $report))
        Write-SRAtomic (Join-Path $Frame.runDir 'dashboard.html') $html
    }
}
function Enter-SRTenantLock($Frame) {
    if(!$Frame.workerId){Set-SRProperty $Frame 'workerId' ([Guid]::NewGuid().ToString('N'))}
    $dir=Join-Path $env:LOCALAPPDATA 'SR_Universal\Locks';[void][IO.Directory]::CreateDirectory($dir)
    $name=([BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($Frame.settings.tenantId)))).Replace('-','')+'.json';$path=Join-Path $dir $name
    $guard=[IO.File]::Open(($path+'.guard'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    try {
        if(Test-Path -LiteralPath $path){$owner=Get-Content -LiteralPath $path -Raw -Encoding UTF8|ConvertFrom-Json
            if($owner.runId -ne $Frame.runId){throw 'Another unresolved run owns this tenant. Resume that run.'}
            if($owner.workerId -ne $Frame.workerId){$stale=$owner.heartbeatUtc -and ([DateTime]::UtcNow-(ConvertTo-SRUtc $owner.heartbeatUtc)).TotalSeconds -gt 120
                if(!$stale -or !$Frame.resumeConfirmedStop){throw 'Another worker owns this run. Stop the prior PAD execution, wait 120 seconds after its last activity, and explicitly resume; no write was dispatched.'}
            }
        }
        Write-SRAtomic $path (ConvertTo-Json -InputObject @{runId=$Frame.runId;runDir=$Frame.runDir;workerId=$Frame.workerId;heartbeatUtc=[DateTime]::UtcNow.ToString('o')} -Compress)
    }finally{$guard.Dispose()}
}
function Exit-SRTenantLock($Frame) {
    $dir=Join-Path $env:LOCALAPPDATA 'SR_Universal\Locks';if(!(Test-Path -LiteralPath $dir)){return}
    $name=([BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($Frame.settings.tenantId)))).Replace('-','')+'.json';$path=Join-Path $dir $name
    $guard=[IO.File]::Open(($path+'.guard'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    try{if(Test-Path -LiteralPath $path){$owner=Get-Content -LiteralPath $path -Raw -Encoding UTF8|ConvertFrom-Json;if($owner.runId -eq $Frame.runId -and $owner.workerId -eq $Frame.workerId){Remove-Item -LiteralPath $path}}}finally{$guard.Dispose()}
}
function Invoke-SRProcessTick([string]$TickB64,[string]$DashboardTemplate) {
    $tick=ConvertFrom-SRB64 $TickB64;$frame=$tick.frame;$dir=$frame.runDir
    $now=[DateTime]::UtcNow.ToString('o')
    if($tick.kind -eq 'NEED_CONTEXT'){return @{status='CONTINUE';frameB64=(ConvertTo-SRTransportB64 (Expand-SRContext $frame))}}
    if($tick.kind -eq 'APPROVAL'){Save-SRContext $frame;Save-SRCheckpoint $frame}
    if($frame.phase -eq 'EXECUTE'){Enter-SRTenantLock $frame}
    switch($tick.kind){
        'REQUEST' {
            $entry=[pscustomobject]@{request=$tick.request;response=$null;nonce=[Guid]::NewGuid().ToString('N')};$frame.trace=@($frame.trace)+@($entry)
            $requestPacket=ConvertTo-SRTransportB64 $tick.request;$framePacket=ConvertTo-SRTransportB64 (Get-SRCompact $frame)
            if($tick.request.write){Enter-SRTenantLock $frame;Add-SRJournal $dir @{at=$now;event='WRITE_INTENT';cursor=$frame.cursor;request=$tick.request}}
            Save-SRCheckpoint $frame
            return @{status='REQUEST';transport=$tick.request.transport;requestB64=$requestPacket;frameB64=$framePacket;runId=$frame.runId;objectKey=if($frame.objectKey){$frame.objectKey}elseif($frame.plan){$frame.plan.ops[$frame.cursor].key}else{'discovery'}}
        }
        'APPROVAL' {
            Write-SRReport $frame $null $DashboardTemplate
            $planFile=Join-Path $dir 'plan.json';Write-SRAtomic $planFile (ConvertTo-Json -InputObject $frame.plan -Depth 100)
            Start-Process -FilePath (Join-Path $dir 'dashboard.html')|Out-Null
            if($frame.settings.mode -eq 'Analyze'){$frame.phase='COMPLETE';Write-SRReport $frame $null $DashboardTemplate -Final;Save-SRCheckpoint $frame;return @{status='COMPLETE';runDir=$dir}}
            Add-Type -AssemblyName System.Windows.Forms
            $counts=($frame.plan.ops|Group-Object status|ForEach-Object{$_.Name+': '+$_.Count}) -join [Environment]::NewLine
            $message='Review dashboard and plan.json before approval.'+[Environment]::NewLine+'Tenant: '+$frame.settings.tenantId+[Environment]::NewLine+'Mode: '+$frame.settings.mode+[Environment]::NewLine+$counts+[Environment]::NewLine+'Approve this complete batch, including activation of sets explicitly marked Active = Yes after inactive readback?' 
            if((Show-SRForegroundMessage $message 'Approve actual configuration writes' 'YesNo') -ne 'Yes'){return @{status='CANCELLED';runDir=$dir}}
            Enter-SRTenantLock $frame;$frame.approvedFingerprint=$frame.plan.fingerprint;$frame.phase='EXECUTE';$frame.cursor=0;$frame.trace=@();$frame.reconcile=$false
            $frame|Add-Member -NotePropertyName objectStartedAt -NotePropertyValue ([DateTime]::UtcNow.ToString('o')) -Force
            Add-SRJournal $dir @{at=$now;event='BATCH_APPROVED';fingerprint=$frame.plan.fingerprint;tenant=$frame.settings.tenantId}
        }
        'OUTCOME' {
            $out=$tick.outcome;if($frame.objectStartedAt){$out|Add-Member -NotePropertyName elapsedMs -NotePropertyValue (([DateTime]::UtcNow-(ConvertTo-SRUtc $frame.objectStartedAt)).TotalMilliseconds) -Force};Add-SRJournal $dir @{at=$now;event='OUTCOME';outcome=$out}
            Write-SRReport $frame $out $DashboardTemplate
            if($out.halt -or $out.status -eq 'WRITE_UNCONFIRMED'){Save-SRCheckpoint $frame;return @{status='HALTED';message=$out.message;runDir=$dir}}
            if($out.record -and $out.status -in @('CREATED_VERIFIED','UPDATED_VERIFIED','RECONCILED_VERIFIED') -and $out.module -in @('screening_questions','job_specific_questions')){Add-Content -LiteralPath (Join-Path $dir 'verified-questions.jsonl') -Value (ConvertTo-Json -InputObject $out.record -Depth 50 -Compress) -Encoding UTF8;if($frame.inventory){$frame.inventory.questions=@($frame.inventory.questions|Where-Object{$_.id -ne $out.recordId})+@($out.record)}}
            $frame.cursor++;$frame.trace=@();$frame.reconcile=$false;$frame|Add-Member -NotePropertyName objectStartedAt -NotePropertyValue ([DateTime]::UtcNow.ToString('o')) -Force
        }
        'COMPLETE' {$frame.phase='COMPLETE';Write-SRReport $frame $null $DashboardTemplate -Final;Exit-SRTenantLock $frame;Save-SRCheckpoint $frame;return @{status='COMPLETE';runDir=$dir}}
        default {
            Add-SRJournal $dir @{at=$now;event='ERROR';error=$tick.error}
            if($frame.phase -eq 'EXECUTE'){$full=Expand-SRContext $frame;$op=@($full.plan.ops)[$frame.cursor];if($op){$hadWrite=@($frame.trace|Where-Object{$_.request.write}).Count -gt 0;$out=@{key=$op.key;module=$op.module;name=$op.name;status=if($hadWrite){'WRITE_UNCONFIRMED'}else{'VALIDATION_FAILED'};code=$tick.error.code;message=$tick.error.message;halt=$true};Add-SRJournal $dir @{at=$now;event='OUTCOME';outcome=$out};Write-SRReport $frame $out $DashboardTemplate;Save-SRCheckpoint $frame}}
            return @{status='HALTED';message=$tick.error.message;runDir=$dir}
        }
    }
    Save-SRCheckpoint $frame
    return @{status='CONTINUE';frameB64=(ConvertTo-SRTransportB64 (Get-SRCompact $frame));runDir=$dir}
}
function Invoke-SRCompleteRequest([string]$FrameB64,[string]$ResponseB64) {
    $frame=ConvertFrom-SRB64 $FrameB64;$response=ConvertFrom-SRB64 $ResponseB64;$last=@($frame.trace)[-1]
    if($frame.phase -eq 'EXECUTE'){Enter-SRTenantLock $frame}
    $guard=[IO.File]::Open((Join-Path $frame.runDir 'checkpoint.guard'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    try {
    $disk=Get-Content -LiteralPath (Join-Path $frame.runDir 'checkpoint.json') -Raw -Encoding UTF8|ConvertFrom-Json;$pending=@($disk.trace)[-1];if($disk.cursor -ne $frame.cursor -or $pending.nonce -ne $last.nonce -or $null -ne $pending.response){throw 'Stale or already consumed request receipt. No state overwritten.'}
    if($null -ne $last.response){throw 'Refusing to overwrite an existing request receipt.'};$last.response=$response
    Add-SRJournal $frame.runDir @{at=[DateTime]::UtcNow.ToString('o');event='REQUEST_RECEIPT';tag=$last.request.tag;http=$response.status;write=$last.request.write}
    Save-SRCheckpoint $frame
    return @{status='CONTINUE';frameB64=(ConvertTo-SRTransportB64 (Get-SRCompact $frame))}
    }finally{$guard.Dispose()}
}
