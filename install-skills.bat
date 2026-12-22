@echo off
setlocal EnableDelayedExpansion
title opencode Skills Installer

set "OC_DIR=%USERPROFILE%\.config\opencode"
set "SKILLS=%OC_DIR%\skills"
set "WORK=%TEMP%\opencode-skills-install"
set "CLEAN_PS=%WORK%\clean-previous.ps1"
set "PICK_PS=%WORK%\pick.ps1"
set "ITEMS_FILE=%WORK%\items.txt"
set "SEL_FILE=%WORK%\selection.txt"
set "TUIWANT_FILE=%WORK%\tui-want.txt"
set "WARM_DIR=%WORK%\warm"

set "INSTALLED="
set "SKIPPED="
set "FAILED="
set "EXITCODE=0"

echo.
echo ============================================
echo   opencode Skills Installer
echo ============================================
echo.
echo   Target: %SKILLS%
echo.

rem --- prerequisites ---
where curl.exe >nul 2>nul
if errorlevel 1 (
    echo   [ERROR] curl.exe not found. Windows 10 1803+ required.
    set "EXITCODE=1"
    goto :end
)

where opencode >nul 2>nul
if errorlevel 1 (
    echo   [WARN] opencode not found in PATH. Skills will still be installed.
    echo.
)

where npm >nul 2>nul
if errorlevel 1 (
    echo   [WARN] npm not found in PATH. Plugin installs may be limited.
    echo.
)

if not exist "%OC_DIR%" mkdir "%OC_DIR%"
if not exist "%SKILLS%" mkdir "%SKILLS%"
if not exist "%WORK%" mkdir "%WORK%"
if errorlevel 1 (
    echo   [ERROR] could not create OpenCode directories
    set "EXITCODE=1"
    goto :end
)

rem --- pick what to install (checklist) ---
call :pick

call :install_policy
if errorlevel 1 goto :end

rem --- skills ---
call :want skill:skill-creator
if not errorlevel 1 call :install_skill skill-creator               anthropics/skills                skills/skill-creator
call :want skill:webapp-testing
if not errorlevel 1 call :install_skill webapp-testing              anthropics/skills                skills/webapp-testing
call :want skill:cloudflare
if not errorlevel 1 call :install_skill cloudflare                  cloudflare/skills                skills/cloudflare
call :want skill:stop-slop
if not errorlevel 1 call :install_skill stop-slop                   hardikpandya/stop-slop
call :want skill:human-writing
if not errorlevel 1 call :install_skill human-writing                codemistake/human-writing
call :want skill:humanizer
if not errorlevel 1 call :install_skill humanizer                    blader/humanizer
call :want skill:vercel-react-best-practices
if not errorlevel 1 call :install_skill vercel-react-best-practices vercel-labs/agent-skills          skills/react-best-practices
call :want skill:understand
if not errorlevel 1 call :install_skill understand                  Egonex-AI/Understand-Anything    understand-anything-plugin/skills/understand
call :want skill:design-taste-frontend
if not errorlevel 1 call :install_skill design-taste-frontend        Leonxlnx/taste-skill             skills/taste-skill
call :want skill:context-compression
if not errorlevel 1 call :install_skill context-compression          muratcankoylan/Agent-Skills-for-Context-Engineering skills/context-compression
call :want skill:prompt-engineering-patterns
if not errorlevel 1 call :install_skill prompt-engineering-patterns  wshobson/agents                  plugins/llm-application-dev/skills/prompt-engineering-patterns
call :want skill:docx
if not errorlevel 1 call :install_skill docx                         anthropics/skills                skills/docx
call :want skill:pdf
if not errorlevel 1 call :install_skill pdf                          anthropics/skills                skills/pdf
call :want skill:xlsx
if not errorlevel 1 call :install_skill xlsx                         anthropics/skills                skills/xlsx
call :want skill:doc-coauthoring
if not errorlevel 1 call :install_skill doc-coauthoring               anthropics/skills                skills/doc-coauthoring
call :want skill:security-audit
if not errorlevel 1 call :install_skill security-audit                cloudflare/security-audit-skill  skills/security-audit
call :want skill:unslop
if not errorlevel 1 call :install_skill unslop                        heydamir/unslop                  skills/unslop
call :want skill:ppt-design-skill
if not errorlevel 1 call :install_skill ppt-design-skill              sunchaokun/PPT-Design-Skill      skill
call :want skill:typeui-fundamentals
if not errorlevel 1 call :install_skill typeui-fundamentals           bergside/typeui                  skills/fundamentals
call :want skill:modern-web-guidance
if not errorlevel 1 call :install_skill modern-web-guidance           GoogleChrome/modern-web-guidance skills/modern-web-guidance
call :want skill:ponytail
if not errorlevel 1 call :install_skill ponytail                      DietrichGebert/ponytail          skills/ponytail
call :want skill:ascii-art-diagrams
if not errorlevel 1 call :install_skill ascii-art-diagrams            jasnell/opencode-skill-ascii-art-diagrams
call :want skill:reverse-engineer-anything
if not errorlevel 1 call :install_skill reverse-engineer-anything     morluto/rea                      .agents/skills/reverse-engineer-anything
call :want skill:brag
if not errorlevel 1 call :install_skill brag                          latent-spaces/brag               skills/brag

rem --- plugins ---
call :install_plugins

rem --- ai-memory is no longer installed by this pack ---

rem --- shell non-interactive strategy (merged into AGENTS.md) ---
call :install_shell_strategy

echo.
echo ============================================
echo   Summary
echo ============================================
if defined INSTALLED echo   Installed:!INSTALLED!
if defined SKIPPED  echo   Skipped  :!SKIPPED!
if defined FAILED   echo   Failed   :!FAILED!
call :verify_config
echo.
echo   Restart opencode to load the new skills and plugins.
echo   Verify plugins with: opencode plugin list
echo   Check config: %OC_DIR%\opencode.json

rd /s /q "%WORK%" 2>nul

:end
endlocal & exit /b %EXITCODE%

rem ============================================================
rem :verify_config
rem   Read back opencode.json and cli.json. A run that dies part way
rem   through can leave the plugin arrays empty while every package
rem   sits in the cache, so report the count instead of guessing.
rem ============================================================
:verify_config
set "VC_PS=%WORK%\verify-config.ps1"
> "%VC_PS%" echo $ErrorActionPreference = 'Stop'
>>"%VC_PS%" echo foreach ($n in @('opencode.json','cli.json')) {
>>"%VC_PS%" echo   $p = Join-Path '%OC_DIR%' $n
>>"%VC_PS%" echo   if (-not (Test-Path -LiteralPath $p)) { Write-Output ('CONFIG ' + $n + ': missing'); continue }
>>"%VC_PS%" echo   try { $c = Get-Content -LiteralPath $p -Raw ^| ConvertFrom-Json } catch { Write-Output ('CONFIG ' + $n + ': unreadable'); continue }
>>"%VC_PS%" echo   $list = @($c.plugins ^| ForEach-Object { if ($_ -is [string]) { $_ } else { $_.package } })
>>"%VC_PS%" echo   $on = @($list ^| Where-Object { $_ -notlike '-*' }).Count
>>"%VC_PS%" echo   $off = @($list ^| Where-Object { $_ -like '-*' }).Count
>>"%VC_PS%" echo   Write-Output ('CONFIG ' + $n + ': ' + $on + ' enabled, ' + $off + ' disabled')
>>"%VC_PS%" echo }
>>"%VC_PS%" echo $s = Join-Path '%OC_DIR%' 'skills'
>>"%VC_PS%" echo if (Test-Path -LiteralPath $s) { Write-Output ('CONFIG skills: ' + @(Get-ChildItem -LiteralPath $s -Directory).Count) }
powershell -NoProfile -ExecutionPolicy Bypass -File "%VC_PS%"
if errorlevel 1 (
    echo   [WARN] could not read the config back
    exit /b 0
)
exit /b 0

rem ============================================================
rem :pick
rem   Show a checkbox list of every skill and plugin, plus
rem   "Select all", "Deselect all" and a "Delete previous skills
rem   and plugins" checkbox. The selection is written to
rem   %SEL_FILE% and every install step is gated by :want.
rem   The UI is a generated PowerShell script: cmd cannot draw a
rem   list, and [Console]::ReadKey does not beep on a wrong key.
rem ============================================================
:pick
call :pick_items
> "%PICK_PS%" echo param([string]$Items, [string]$Out)
>>"%PICK_PS%" echo $ErrorActionPreference = 'Stop'
>>"%PICK_PS%" echo if (-not $Items) { $Items = Join-Path $PSScriptRoot 'items.txt' }
>>"%PICK_PS%" echo if (-not $Out) { $Out = Join-Path $PSScriptRoot 'selection.txt' }
>>"%PICK_PS%" echo $enc = New-Object System.Text.UTF8Encoding($false)
>>"%PICK_PS%" echo function Save([string[]]$lines) { [System.IO.File]::WriteAllLines($Out, $lines, $enc) }
>>"%PICK_PS%" echo try { $null = [Console]::KeyAvailable } catch {
>>"%PICK_PS%" echo   $lines = @()
>>"%PICK_PS%" echo   foreach ($l in @(Get-Content -LiteralPath $Items)) { $t = $l.Trim(); if ($t -ne '') { $lines += $t } }
>>"%PICK_PS%" echo   $lines += 'clean:0'
>>"%PICK_PS%" echo   Save $lines
>>"%PICK_PS%" echo   exit 0
>>"%PICK_PS%" echo }
>>"%PICK_PS%" echo $list = @()
>>"%PICK_PS%" echo foreach ($l in @(Get-Content -LiteralPath $Items)) { $t = $l.Trim(); if ($t -ne '') { $list += $t } }
>>"%PICK_PS%" echo $n = $list.Count
>>"%PICK_PS%" echo $checked = @()
>>"%PICK_PS%" echo for ($i = 0; $i -lt $n; $i++) { $checked += $true }
>>"%PICK_PS%" echo $clean = $false
>>"%PICK_PS%" echo $cur = 0
>>"%PICK_PS%" echo $rows = $n + 4
>>"%PICK_PS%" echo $top = 0
>>"%PICK_PS%" echo $map = @()
>>"%PICK_PS%" echo $prev = ''
>>"%PICK_PS%" echo for ($i = 0; $i -lt $n; $i++) {
>>"%PICK_PS%" echo   $id = $list[$i]
>>"%PICK_PS%" echo   $g = $id.Substring(0, $id.IndexOf(':'))
>>"%PICK_PS%" echo   if ($g -ne $prev) { $prev = $g; $map += ('#' + $g) }
>>"%PICK_PS%" echo   $map += [string]$i
>>"%PICK_PS%" echo }
>>"%PICK_PS%" echo function Draw {
>>"%PICK_PS%" echo   [Console]::Clear()
>>"%PICK_PS%" echo   $wh = [Console]::WindowHeight
>>"%PICK_PS%" echo   $vh = $wh - 10
>>"%PICK_PS%" echo   if ($vh -lt 4) { $vh = 4 }
>>"%PICK_PS%" echo   if ($vh -gt $map.Count) { $vh = $map.Count }
>>"%PICK_PS%" echo   $cline = -1
>>"%PICK_PS%" echo   if ($cur -lt $n) {
>>"%PICK_PS%" echo     for ($p = 0; $p -lt $map.Count; $p++) { if ($map[$p] -eq [string]$cur) { $cline = $p; break } }
>>"%PICK_PS%" echo   }
>>"%PICK_PS%" echo   if ($cline -ge 0) {
>>"%PICK_PS%" echo     if ($cline -lt $script:top) { $script:top = $cline }
>>"%PICK_PS%" echo     if ($cline -ge $script:top + $vh) { $script:top = $cline - $vh + 1 }
>>"%PICK_PS%" echo   }
>>"%PICK_PS%" echo   $maxTop = $map.Count - $vh
>>"%PICK_PS%" echo   if ($maxTop -lt 0) { $maxTop = 0 }
>>"%PICK_PS%" echo   if ($script:top -gt $maxTop) { $script:top = $maxTop }
>>"%PICK_PS%" echo   if ($script:top -lt 0) { $script:top = 0 }
>>"%PICK_PS%" echo   [Console]::WriteLine('  Select what to install')
>>"%PICK_PS%" echo   [Console]::WriteLine('')
>>"%PICK_PS%" echo   for ($r = 0; $r -lt $vh; $r++) {
>>"%PICK_PS%" echo     $p = $script:top + $r
>>"%PICK_PS%" echo     if ($p -ge $map.Count) { [Console]::WriteLine(''); continue }
>>"%PICK_PS%" echo     $e = $map[$p]
>>"%PICK_PS%" echo     if ($e.StartsWith('#')) { [Console]::WriteLine('  [' + $e.Substring(1) + ']'); continue }
>>"%PICK_PS%" echo     $i = [int]$e
>>"%PICK_PS%" echo     $mark = ' '
>>"%PICK_PS%" echo     if ($checked[$i]) { $mark = 'x' }
>>"%PICK_PS%" echo     $id = $list[$i]
>>"%PICK_PS%" echo     $line = '   [' + $mark + '] ' + $id.Substring($id.IndexOf(':') + 1)
>>"%PICK_PS%" echo     if ($i -eq $cur) { [Console]::WriteLine(' * ' + $line) } else { [Console]::WriteLine('   ' + $line) }
>>"%PICK_PS%" echo   }
>>"%PICK_PS%" echo   [Console]::WriteLine('')
>>"%PICK_PS%" echo   $opt = @('Select all', 'Deselect all', 'Delete previous skills and plugins')
>>"%PICK_PS%" echo   for ($j = 0; $j -lt 3; $j++) {
>>"%PICK_PS%" echo     $k = $n + $j
>>"%PICK_PS%" echo     $mark = ' '
>>"%PICK_PS%" echo     if ($j -eq 2 -and $clean) { $mark = 'x' }
>>"%PICK_PS%" echo     $line = '   [' + $mark + '] ' + $opt[$j]
>>"%PICK_PS%" echo     if ($k -eq $cur) { [Console]::WriteLine(' * ' + $line) } else { [Console]::WriteLine('   ' + $line) }
>>"%PICK_PS%" echo   }
>>"%PICK_PS%" echo   $k = $n + 3
>>"%PICK_PS%" echo   if ($k -eq $cur) { [Console]::WriteLine(' *   [ Install ]') } else { [Console]::WriteLine('     [ Install ]') }
>>"%PICK_PS%" echo   [Console]::WriteLine('')
>>"%PICK_PS%" echo   $ft = '  Up/Down move  Space toggle  A all  N none  C clean  Enter install'
>>"%PICK_PS%" echo   if ($ft.Length -gt [Console]::WindowWidth - 1) { $ft = $ft.Substring(0, [Console]::WindowWidth - 1) }
>>"%PICK_PS%" echo   [Console]::Write($ft)
>>"%PICK_PS%" echo }
>>"%PICK_PS%" echo while ($true) {
>>"%PICK_PS%" echo   Draw
>>"%PICK_PS%" echo   $key = [Console]::ReadKey($true)
>>"%PICK_PS%" echo   $k = $key.Key
>>"%PICK_PS%" echo   if ($k -eq 'UpArrow') { $cur = $cur - 1; if ($cur -lt 0) { $cur = $rows - 1 } }
>>"%PICK_PS%" echo   elseif ($k -eq 'DownArrow') { $cur = $cur + 1; if ($cur -ge $rows) { $cur = 0 } }
>>"%PICK_PS%" echo   elseif ($k -eq 'Spacebar') {
>>"%PICK_PS%" echo     if ($cur -lt $n) { $checked[$cur] = -not $checked[$cur] }
>>"%PICK_PS%" echo     elseif ($cur -eq $n) { for ($i = 0; $i -lt $n; $i++) { $checked[$i] = $true } }
>>"%PICK_PS%" echo     elseif ($cur -eq $n + 1) { for ($i = 0; $i -lt $n; $i++) { $checked[$i] = $false } }
>>"%PICK_PS%" echo     elseif ($cur -eq $n + 2) { $clean = -not $clean }
>>"%PICK_PS%" echo     elseif ($cur -eq $n + 3) { break }
>>"%PICK_PS%" echo   }
>>"%PICK_PS%" echo   elseif ($k -eq 'Enter') { break }
>>"%PICK_PS%" echo   elseif ($k -eq 'A') { for ($i = 0; $i -lt $n; $i++) { $checked[$i] = $true } }
>>"%PICK_PS%" echo   elseif ($k -eq 'N') { for ($i = 0; $i -lt $n; $i++) { $checked[$i] = $false } }
>>"%PICK_PS%" echo   elseif ($k -eq 'C') { $clean = -not $clean }
>>"%PICK_PS%" echo   elseif ($k -eq 'Escape') { break }
>>"%PICK_PS%" echo }
>>"%PICK_PS%" echo $lines = @()
>>"%PICK_PS%" echo for ($i = 0; $i -lt $n; $i++) { if ($checked[$i]) { $lines += $list[$i] } }
>>"%PICK_PS%" echo if ($clean) { $lines += 'clean:1' } else { $lines += 'clean:0' }
>>"%PICK_PS%" echo Save $lines
powershell -NoProfile -ExecutionPolicy Bypass -File "%PICK_PS%" -Items "%ITEMS_FILE%" -Out "%SEL_FILE%"
if errorlevel 1 (
    echo   [WARN] selection prompt failed - installing everything
    copy /y "%ITEMS_FILE%" "%SEL_FILE%" >nul
    >>"%SEL_FILE%" echo clean:0
)
set "CLEAN_FLAG=0"
if exist "%SEL_FILE%" findstr /x /c:"clean:1" "%SEL_FILE%" >nul 2>nul
if not errorlevel 1 set "CLEAN_FLAG=1"
if "%CLEAN_FLAG%"=="1" (
    echo   [CLEAN] removing the previous skills and plugins first
    call :clean_previous
)
exit /b 0

rem ============================================================
rem :pick_items
rem   The checklist source: one id per line, grouped by prefix.
rem ============================================================
:pick_items
> "%ITEMS_FILE%" echo skill:skill-creator
>>"%ITEMS_FILE%" echo skill:webapp-testing
>>"%ITEMS_FILE%" echo skill:cloudflare
>>"%ITEMS_FILE%" echo skill:stop-slop
>>"%ITEMS_FILE%" echo skill:human-writing
>>"%ITEMS_FILE%" echo skill:humanizer
>>"%ITEMS_FILE%" echo skill:vercel-react-best-practices
>>"%ITEMS_FILE%" echo skill:understand
>>"%ITEMS_FILE%" echo skill:design-taste-frontend
>>"%ITEMS_FILE%" echo skill:context-compression
>>"%ITEMS_FILE%" echo skill:prompt-engineering-patterns
>>"%ITEMS_FILE%" echo skill:docx
>>"%ITEMS_FILE%" echo skill:pdf
>>"%ITEMS_FILE%" echo skill:xlsx
>>"%ITEMS_FILE%" echo skill:doc-coauthoring
>>"%ITEMS_FILE%" echo skill:security-audit
>>"%ITEMS_FILE%" echo skill:unslop
>>"%ITEMS_FILE%" echo skill:ppt-design-skill
>>"%ITEMS_FILE%" echo skill:typeui-fundamentals
>>"%ITEMS_FILE%" echo skill:modern-web-guidance
>>"%ITEMS_FILE%" echo skill:ponytail
>>"%ITEMS_FILE%" echo skill:ascii-art-diagrams
>>"%ITEMS_FILE%" echo skill:reverse-engineer-anything
>>"%ITEMS_FILE%" echo skill:brag
>>"%ITEMS_FILE%" echo plugin:superpowers
>>"%ITEMS_FILE%" echo plugin:@tarquinen/opencode-dcp
>>"%ITEMS_FILE%" echo plugin:opencode-wakatime
>>"%ITEMS_FILE%" echo plugin:opencode-retitle
>>"%ITEMS_FILE%" echo plugin:@atonev/opencode-short-term-memory
>>"%ITEMS_FILE%" echo plugin:@firecrawl/opencode
>>"%ITEMS_FILE%" echo plugin:opencode-see-image
>>"%ITEMS_FILE%" echo plugin:context-mode
>>"%ITEMS_FILE%" echo tui:@streetturtle/opencode-current-model
>>"%ITEMS_FILE%" echo tui:@streetturtle/opencode-current-prompt
>>"%ITEMS_FILE%" echo tui:opencode-dir-tree-tui
>>"%ITEMS_FILE%" echo tui:@streetturtle/opencode-session-tokens
>>"%ITEMS_FILE%" echo tui:opencode-plugin-session-token-summary
>>"%ITEMS_FILE%" echo tui:opencode-skills-tui
>>"%ITEMS_FILE%" echo disabled:@bastiangx/opencode-unmoji
>>"%ITEMS_FILE%" echo disabled:opencode-mermaid-renderer
>>"%ITEMS_FILE%" echo disabled:@franlol/opencode-md-table-formatter
>>"%ITEMS_FILE%" echo disabled:@spoons-and-mirrors/subtask2
>>"%ITEMS_FILE%" echo disabled:opencode-zellij-namer
exit /b 0

rem ============================================================
rem :want  "id"
rem   Returns 0 when the id was selected, 1 otherwise.
rem   A missing selection file means "everything selected".
rem ============================================================
:want
if not exist "%SEL_FILE%" exit /b 0
findstr /x /c:"%~1" "%SEL_FILE%" >nul 2>nul
exit /b

rem ============================================================
rem :clean_previous
rem   Delete every skill directory and every registered plugin,
rem   then cut the OPENCODE-MANAGED blocks out of AGENTS.md.
rem   The PowerShell body lives in a file: a "-Command" string
rem   reaches PowerShell with quotes eaten by cmd.
rem ============================================================
:clean_previous
> "%CLEAN_PS%" echo $ErrorActionPreference = 'Stop'
>>"%CLEAN_PS%" echo $enc = New-Object System.Text.UTF8Encoding($false)
>>"%CLEAN_PS%" echo $skills = Join-Path '%OC_DIR%' 'skills'
>>"%CLEAN_PS%" echo $count = 0
>>"%CLEAN_PS%" echo if (Test-Path -LiteralPath $skills) {
>>"%CLEAN_PS%" echo   foreach ($d in @(Get-ChildItem -LiteralPath $skills -Directory)) { Remove-Item -LiteralPath $d.FullName -Recurse -Force; $count++ }
>>"%CLEAN_PS%" echo }
>>"%CLEAN_PS%" echo Write-Output ('REMOVED_SKILLS ' + $count)
>>"%CLEAN_PS%" echo $cfg = Join-Path '%OC_DIR%' 'opencode.json'
>>"%CLEAN_PS%" echo $count = 0
>>"%CLEAN_PS%" echo if (Test-Path -LiteralPath $cfg) {
>>"%CLEAN_PS%" echo   $c = Get-Content -LiteralPath $cfg -Raw ^| ConvertFrom-Json
>>"%CLEAN_PS%" echo   $count = @($c.plugins).Count
>>"%CLEAN_PS%" echo   $c.plugins = @()
>>"%CLEAN_PS%" echo   [System.IO.File]::WriteAllText($cfg, ($c ^| ConvertTo-Json -Depth 40), $enc)
>>"%CLEAN_PS%" echo }
>>"%CLEAN_PS%" echo Write-Output ('REMOVED_PLUGINS ' + $count)
>>"%CLEAN_PS%" echo $local = Join-Path '%OC_DIR%' 'plugins'
>>"%CLEAN_PS%" echo $count = 0
>>"%CLEAN_PS%" echo if (Test-Path -LiteralPath $local) {
>>"%CLEAN_PS%" echo   foreach ($d in @(Get-ChildItem -LiteralPath $local -Directory)) { Remove-Item -LiteralPath $d.FullName -Recurse -Force; $count++ }
>>"%CLEAN_PS%" echo }
>>"%CLEAN_PS%" echo Write-Output ('REMOVED_LOCAL ' + $count)
>>"%CLEAN_PS%" echo $cli = Join-Path '%OC_DIR%' 'cli.json'
>>"%CLEAN_PS%" echo $count = 0
>>"%CLEAN_PS%" echo if (Test-Path -LiteralPath $cli) {
>>"%CLEAN_PS%" echo   $c = Get-Content -LiteralPath $cli -Raw ^| ConvertFrom-Json
>>"%CLEAN_PS%" echo   $count = @($c.plugins).Count
>>"%CLEAN_PS%" echo   $c.plugins = @()
>>"%CLEAN_PS%" echo   [System.IO.File]::WriteAllText($cli, ($c ^| ConvertTo-Json -Depth 40), $enc)
>>"%CLEAN_PS%" echo }
>>"%CLEAN_PS%" echo Write-Output ('REMOVED_TUI ' + $count)
>>"%CLEAN_PS%" echo $agents = Join-Path '%OC_DIR%' 'AGENTS.md'
>>"%CLEAN_PS%" echo if (Test-Path -LiteralPath $agents) {
>>"%CLEAN_PS%" echo   $L = [char]60
>>"%CLEAN_PS%" echo   $B = [char]33
>>"%CLEAN_PS%" echo   $G = [char]62
>>"%CLEAN_PS%" echo   $D = [string][char]45 + [char]45
>>"%CLEAN_PS%" echo   $raw = Get-Content -LiteralPath $agents -Raw
>>"%CLEAN_PS%" echo   foreach ($name in @('OPENCODE-MANAGED-POLICY','OPENCODE-MANAGED:karpathy-skills','OPENCODE-MANAGED:rea','OPENCODE-MANAGED:shell-strategy')) {
>>"%CLEAN_PS%" echo     $open = $L + $B + $D + ' ' + $name + ':START ' + $D + $G
>>"%CLEAN_PS%" echo     $shut = $L + $B + $D + ' ' + $name + ':END ' + $D + $G
>>"%CLEAN_PS%" echo     while ($true) {
>>"%CLEAN_PS%" echo       $i = $raw.IndexOf($open, [System.StringComparison]::Ordinal)
>>"%CLEAN_PS%" echo       if ($i -lt 0) { break }
>>"%CLEAN_PS%" echo       $j = $raw.IndexOf($shut, $i, [System.StringComparison]::Ordinal)
>>"%CLEAN_PS%" echo       if ($j -lt 0) { break }
>>"%CLEAN_PS%" echo       $raw = $raw.Remove($i, ($j + $shut.Length) - $i)
>>"%CLEAN_PS%" echo     }
>>"%CLEAN_PS%" echo   }
>>"%CLEAN_PS%" echo   $raw = [regex]::Replace($raw, '(\r?\n){3,}', ([Environment]::NewLine + [Environment]::NewLine))
>>"%CLEAN_PS%" echo   [System.IO.File]::WriteAllText($agents, $raw.Trim() + [Environment]::NewLine, $enc)
>>"%CLEAN_PS%" echo   Write-Output 'CLEANED_AGENTS'
>>"%CLEAN_PS%" echo }
>>"%CLEAN_PS%" echo Write-Output 'DONE'
powershell -NoProfile -ExecutionPolicy Bypass -File "%CLEAN_PS%"
if errorlevel 1 (
    echo   [WARN] could not remove the previous install completely
    set "EXITCODE=1"
)
exit /b 0

rem ============================================================
rem :install_policy
rem   Add the managed global policy without replacing user rules.
rem ============================================================
:install_policy
setlocal DisableDelayedExpansion
set "POLICY=%OC_DIR%\AGENTS.md"
powershell -NoProfile -Command "$p='%POLICY%'; $c=if(Test-Path -LiteralPath $p){Get-Content -LiteralPath $p -Raw}else{''}; if($c -match 'OPENCODE-MANAGED-POLICY:START'){Write-Output 'SKIP'; exit 0}; $b=@('','<!-- OPENCODE-MANAGED-POLICY:START -->','## Global OpenCode Policy','','### GitHub and remote actions','- Do not run git push, create pull requests, issues, releases, or publish artifacts without direct user request.','- Do not suggest GitHub remote actions as an automatic next step.','- Local workflow commits are allowed when part of the task.','','### Efficient context usage','- Keep ordinary responses concise, while keeping plans, code, errors, verification results, and required process steps complete.','- Do not reread already established context unless new evidence or the current task requires it.','- Read only files relevant to the current task.','- Delegate broad, independent exploration when that reduces context usage.','- Do not start research workflows unless relevant to the request.','','### Quality workflow','- Keep the full Superpowers workflow active, including brainstorming, planning, TDD, debugging, review, verification, and justified subagent use.','- Direct user instructions take precedence over these defaults.','<!-- OPENCODE-MANAGED-POLICY:END -->'); Add-Content -LiteralPath $p -Value $b -Encoding UTF8; exit 0"
if errorlevel 1 (
    echo   [ERROR] could not write global AGENTS.md policy
    endlocal & set "EXITCODE=1" & exit /b 1
)
if exist "%POLICY%" (
    findstr /c:"OPENCODE-MANAGED-POLICY:START" "%POLICY%" >nul 2>nul
    if not errorlevel 1 echo   [OK] global AGENTS.md policy checked
)
endlocal & exit /b 0

rem ============================================================
rem :install_skill  "name" "owner/repo" ["subpath/inside/zip"]
rem ============================================================
:install_skill
set "SKILL=%~1"
set "REPO=%~2"
set "SUBPATH=%~3"

if exist "%SKILLS%\%SKILL%\SKILL.md" (
    echo   [SKIP] %SKILL% already installed
    set "SKIPPED=!SKIPPED! %SKILL%"
    exit /b 0
)

echo   [INSTALL] %SKILL%
curl -L -s --fail -o "%WORK%\%SKILL%.zip" "https://github.com/%REPO%/archive/refs/heads/main.zip"
if errorlevel 1 (
    echo   [ERROR] download failed for %SKILL%
    set "FAILED=!FAILED! %SKILL%"
    set "EXITCODE=1"
    exit /b 1
)

powershell -NoProfile -Command "Expand-Archive -LiteralPath '%WORK%\%SKILL%.zip' -DestinationPath '%WORK%\%SKILL%' -Force"
if errorlevel 1 (
    echo   [ERROR] extract failed for %SKILL%
    set "FAILED=!FAILED! %SKILL%"
    set "EXITCODE=1"
    exit /b 1
)

set "ROOT="
for /d %%d in ("%WORK%\%SKILL%\*") do set "ROOT=%%d"
if "%ROOT%"=="" (
    echo   [ERROR] no extracted folder for %SKILL%
    set "FAILED=!FAILED! %SKILL%"
    set "EXITCODE=1"
    exit /b 1
)

set "SRC=%ROOT%"
if not "%SUBPATH%"=="" set "SRC=%ROOT%\%SUBPATH%"

if not exist "%SRC%\SKILL.md" (
    echo   [ERROR] SKILL.md not found for %SKILL%
    set "FAILED=!FAILED! %SKILL%"
    set "EXITCODE=1"
    exit /b 1
)

robocopy "%SRC%" "%SKILLS%\%SKILL%" /E /NFL /NDL /NJH /NJS >nul
if errorlevel 8 (
    echo   [ERROR] copy failed for %SKILL%
    set "FAILED=!FAILED! %SKILL%"
    set "EXITCODE=1"
    exit /b 1
)

echo   [OK] %SKILL%
set "INSTALLED=!INSTALLED! %SKILL%"
exit /b 0

rem ============================================================
rem :install_plugins
rem   Installs the selected plugins. The package cache is warmed
rem   through "opencode plugin add" in an isolated config dir, so
rem   the real opencode.json is written ONCE by :write_opencode.
rem   Calling "opencode plugin add" against the real config made
rem   the running service reload every plugin on each call, which
rem   is what made the TUI sit on "Loading plugins..." after a
rem   reinstall.
rem ============================================================
:install_plugins
call :fix_bom

rem --- superpowers package (npm) ---
call :want plugin:superpowers
if errorlevel 1 goto :ip_after_superpowers
where npm >nul 2>nul
if errorlevel 1 (
    echo   [WARN] npm not found - skipping superpowers package install
) else (
    echo   [INSTALL] superpowers package ^(npm^)
    pushd "%OC_DIR%" 2>nul
    if errorlevel 1 (
        echo   [WARN] cannot access %OC_DIR% for npm install
    ) else (
        call npm install --no-fund --no-audit "@opencode-ai/plugin@1.18.13" "superpowers@https://codeload.github.com/obra/superpowers/tar.gz/refs/heads/main"
        set "NPMRC=!errorlevel!"
        if not exist "%OC_DIR%\node_modules\superpowers\package.json" (
            echo   [WARN] superpowers package missing - retrying npm install
            call npm install --no-fund --no-audit "superpowers@https://codeload.github.com/obra/superpowers/tar.gz/refs/heads/main"
            set "NPMRC=!errorlevel!"
        )
        if not exist "%OC_DIR%\node_modules\superpowers\package.json" (
            echo   [ERROR] superpowers package not installed - plugin will fail to load
            set "EXITCODE=1"
        ) else (
            echo   [OK] superpowers package
        )
        popd
    )
)
:ip_after_superpowers

rem --- warm the package cache without touching the real config ---
call :warm_cache

rem --- write opencode.json once, then cli.json ---
call :write_opencode
call :build_tui_want
call :cs_enable

exit /b 0

rem ============================================================
rem :warm_cache
rem   Download every selected package into the OpenCode npm cache
rem   by running "opencode plugin add" with OPENCODE_CONFIG_DIR
rem   pointed at a throwaway directory. The real opencode.json is
rem   not touched, so a running service does not reload plugins.
rem ============================================================
:warm_cache
where opencode >nul 2>nul
if errorlevel 1 exit /b 0
if not exist "%WARM_DIR%" mkdir "%WARM_DIR%"
> "%WARM_DIR%\opencode.json" echo {"$schema":"https://opencode.ai/config.json","plugins":[]}
> "%WARM_DIR%\cli.json" echo {"$schema":"https://opencode.ai/v2/cli.json","plugins":[]}
set "WARM_LIST=@tarquinen/opencode-dcp opencode-wakatime opencode-retitle @atonev/opencode-short-term-memory @firecrawl/opencode opencode-see-image context-mode @streetturtle/opencode-current-model @streetturtle/opencode-current-prompt opencode-dir-tree-tui @streetturtle/opencode-session-tokens opencode-plugin-session-token-summary opencode-skills-tui @bastiangx/opencode-unmoji opencode-mermaid-renderer @franlol/opencode-md-table-formatter @spoons-and-mirrors/subtask2 opencode-zellij-namer"
for %%s in (%WARM_LIST%) do (
    call :want plugin:%%s
    if not errorlevel 1 call :warm_one "%%s"
    call :want tui:%%s
    if not errorlevel 1 call :warm_one "%%s"
    call :want disabled:%%s
    if not errorlevel 1 call :warm_one "%%s"
)
exit /b 0

rem ============================================================
rem :warm_one  "spec"
rem   One "opencode plugin add" against the throwaway config dir.
rem ============================================================
:warm_one
setlocal
set "OPENCODE_CONFIG_DIR=%WARM_DIR%"
call opencode plugin add "%~1" >nul 2>nul
endlocal
exit /b 0

rem ============================================================
rem :write_opencode
rem   Rewrite the plugins array of opencode.json in one pass:
rem   selected server plugins stay enabled, selected disabled
rem   plugins become "-spec", everything else from this pack is
rem   dropped. Foreign entries are kept in front.
rem ============================================================
:write_opencode
set "WO_PS=%WORK%\write-opencode.ps1"
> "%WO_PS%" echo $ErrorActionPreference = 'Stop'
>>"%WO_PS%" echo $enc = New-Object System.Text.UTF8Encoding($false)
>>"%WO_PS%" echo $sel = Join-Path '%WORK%' 'selection.txt'
>>"%WO_PS%" echo $cfg = Join-Path '%OC_DIR%' 'opencode.json'
>>"%WO_PS%" echo $known = @('~/.config/opencode/node_modules/superpowers','@tarquinen/opencode-dcp','opencode-wakatime','opencode-retitle','@slkiser/opencode-quota','@atonev/opencode-short-term-memory','@firecrawl/opencode','opencode-see-image','context-mode','@streetturtle/opencode-current-model','@streetturtle/opencode-current-prompt','opencode-dir-tree-tui','@streetturtle/opencode-session-tokens','opencode-plugin-session-token-summary','opencode-skills-tui','-@bastiangx/opencode-unmoji','-opencode-mermaid-renderer','-@franlol/opencode-md-table-formatter','-@spoons-and-mirrors/subtask2','-opencode-zellij-namer')
>>"%WO_PS%" echo $ids = @()
>>"%WO_PS%" echo if (Test-Path -LiteralPath $sel) { $ids = @(Get-Content -LiteralPath $sel) }
>>"%WO_PS%" echo if (Test-Path -LiteralPath $cfg) { $c = Get-Content -LiteralPath $cfg -Raw ^| ConvertFrom-Json } else { $c = [pscustomobject]@{ '$schema' = 'https://opencode.ai/config.json' } }
>>"%WO_PS%" echo if (-not $c.PSObject.Properties['plugins']) { $c ^| Add-Member -NotePropertyName plugins -NotePropertyValue @() -Force }
>>"%WO_PS%" echo $others = @()
>>"%WO_PS%" echo foreach ($e in @($c.plugins)) { $n = if ($e -is [string]) { $e } else { $e.package }; if ($known -contains $n) { continue }; $others += $e }
>>"%WO_PS%" echo $want = @()
>>"%WO_PS%" echo foreach ($id in $ids) {
>>"%WO_PS%" echo   $t = $id.Trim()
>>"%WO_PS%" echo   if ($t -eq 'plugin:superpowers') { $want += '~/.config/opencode/node_modules/superpowers' }
>>"%WO_PS%" echo   elseif ($t.StartsWith('plugin:')) { $want += $t.Substring(7) }
>>"%WO_PS%" echo   elseif ($t.StartsWith('disabled:')) { $want += '-' + $t.Substring(9) }
>>"%WO_PS%" echo }
>>"%WO_PS%" echo $next = @($others) + @($want)
>>"%WO_PS%" echo $old = (@($c.plugins) ^| ForEach-Object { if ($_ -is [string]) { $_ } else { $_.package } }) -join ';'
>>"%WO_PS%" echo $new = (@($next) ^| ForEach-Object { if ($_ -is [string]) { $_ } else { $_.package } }) -join ';'
>>"%WO_PS%" echo if ($old -eq $new) { Write-Output 'SKIP'; exit 0 }
>>"%WO_PS%" echo $c.plugins = $next
>>"%WO_PS%" echo [System.IO.File]::WriteAllText($cfg, ($c ^| ConvertTo-Json -Depth 32), $enc)
>>"%WO_PS%" echo Write-Output 'WRITTEN'
powershell -NoProfile -ExecutionPolicy Bypass -File "%WO_PS%"
if errorlevel 1 (
    echo   [WARN] could not write opencode.json
    set "EXITCODE=1"
)
exit /b 0

rem ============================================================
rem :build_tui_want
rem   Write the selected TUI widgets to %TUIWANT_FILE% in the
rem   canonical sidebar order, which :cs_enable then applies.
rem ============================================================
:build_tui_want
> "%TUIWANT_FILE%" type nul
call :want tui:@streetturtle/opencode-current-model
if not errorlevel 1 >>"%TUIWANT_FILE%" echo @streetturtle/opencode-current-model
call :want tui:@streetturtle/opencode-current-prompt
if not errorlevel 1 >>"%TUIWANT_FILE%" echo @streetturtle/opencode-current-prompt
call :want tui:opencode-dir-tree-tui
if not errorlevel 1 >>"%TUIWANT_FILE%" echo opencode-dir-tree-tui
call :want tui:@streetturtle/opencode-session-tokens
if not errorlevel 1 >>"%TUIWANT_FILE%" echo @streetturtle/opencode-session-tokens
call :want tui:opencode-plugin-session-token-summary
if not errorlevel 1 >>"%TUIWANT_FILE%" echo opencode-plugin-session-token-summary
call :want tui:opencode-skills-tui
if not errorlevel 1 >>"%TUIWANT_FILE%" echo opencode-skills-tui
exit /b 0

rem ============================================================
rem :fix_bom
rem   OpenCode writes its JSON with a UTF-8 BOM and then refuses
rem   to parse a config that starts with one: "Invalid global
rem   configuration". Rewrite opencode.json and cli.json without
rem   the BOM so the config stays readable. Content is kept
rem   byte-for-byte apart from the leading mark.
rem ============================================================
:fix_bom
powershell -NoProfile -Command "$enc=New-Object System.Text.UTF8Encoding($false); foreach($n in @('opencode.json','cli.json')){ $p=Join-Path '%OC_DIR%' $n; if(-not (Test-Path -LiteralPath $p)){ continue }; $b=[System.IO.File]::ReadAllBytes($p); if($b.Length -ge 3 -and $b[0] -eq 239 -and $b[1] -eq 187 -and $b[2] -eq 191){ $t=$enc.GetString($b,3,$b.Length-3); [System.IO.File]::WriteAllText($p,$t,$enc); Write-Output ('STRIPPED ' + $n) } }"
if errorlevel 1 (
    echo   [WARN] could not normalise BOM in OpenCode config files
    exit /b 1
)
exit /b 0

rem ============================================================
rem :cs_enable
rem   OpenCode loads TUI-only plugins from cli.json, so the pure
rem   "./tui" packages cannot be added with "opencode plugin add".
rem   This rewrites cli.json so the selected widgets sit in the
rem   exact order listed in tui-want.txt, which is the order they
rem   render in the sidebar. Known widgets that were not selected
rem   are dropped. Foreign entries keep their order and stay in front.
rem   The list is deliberately short: reconciliation resolves every
rem   entry at startup, and each resolution costs seconds.
rem ============================================================
:cs_enable
set "CS_ENABLE_PS=%WORK%\cs-enable.ps1"
> "%CS_ENABLE_PS%" echo $p = Join-Path '%OC_DIR%' 'cli.json';
>>"%CS_ENABLE_PS%" echo $known = @('@streetturtle/opencode-current-model','@streetturtle/opencode-current-prompt','opencode-dir-tree-tui','@streetturtle/opencode-session-tokens','opencode-plugin-session-token-summary','opencode-skills-tui');
>>"%CS_ENABLE_PS%" echo $want = @();
>>"%CS_ENABLE_PS%" echo $wf = Join-Path '%WORK%' 'tui-want.txt';
>>"%CS_ENABLE_PS%" echo if (Test-Path -LiteralPath $wf) { $want = @(Get-Content -LiteralPath $wf ^| Where-Object { $_.Trim() -ne '' } ^| ForEach-Object { $_.Trim() }) };
>>"%CS_ENABLE_PS%" echo if (Test-Path -LiteralPath $p) { $c = Get-Content -LiteralPath $p -Raw ^| ConvertFrom-Json } else { $c = [pscustomobject]@{ '$schema' = 'https://opencode.ai/v2/cli.json' } };
>>"%CS_ENABLE_PS%" echo if (-not $c.PSObject.Properties['plugins']) { $c ^| Add-Member -NotePropertyName plugins -NotePropertyValue @() -Force };
>>"%CS_ENABLE_PS%" echo function Base([string]$s) { $t = $s; if ($t.StartsWith('-')) { $t = $t.Substring(1) }; if ($t.StartsWith('./') -or $t.StartsWith('/') -or $t.StartsWith('~')) { return $t }; $i = $t.IndexOf('@', 1); if ($i -gt 0) { $t = $t.Substring(0, $i) }; return $t };
>>"%CS_ENABLE_PS%" echo $others = @();
>>"%CS_ENABLE_PS%" echo foreach ($e in @($c.plugins)) { $n = if ($e -is [string]) { $e } else { $e.package }; if ($known -contains (Base $n)) { continue }; $others += $e };
>>"%CS_ENABLE_PS%" echo $next = @($others) + @($want);
>>"%CS_ENABLE_PS%" echo $old = (@($c.plugins) ^| ForEach-Object { if ($_ -is [string]) { $_ } else { $_.package } }) -join ';';
>>"%CS_ENABLE_PS%" echo $new = (@($next) ^| ForEach-Object { if ($_ -is [string]) { $_ } else { $_.package } }) -join ';';
>>"%CS_ENABLE_PS%" echo if ($old -eq $new) { Write-Output 'SKIP'; exit 0 };
>>"%CS_ENABLE_PS%" echo $c.plugins = $next;
>>"%CS_ENABLE_PS%" echo $enc = New-Object System.Text.UTF8Encoding($false);
>>"%CS_ENABLE_PS%" echo [System.IO.File]::WriteAllText($p, ($c ^| ConvertTo-Json -Depth 20), $enc);
>>"%CS_ENABLE_PS%" echo Write-Output 'ORDERED';
powershell -NoProfile -ExecutionPolicy Bypass -File "%CS_ENABLE_PS%"
if errorlevel 1 (
    echo   [WARN] could not order the TUI plugins in cli.json
    set "EXITCODE=1"
)
exit /b 0

rem ============================================================
rem :install_shell_strategy
rem   Downloads the shell non-interactive strategy and merges it
rem   into the global AGENTS.md. V2 ignores the "instructions"
rem   config field, but always loads AGENTS.md.
rem ============================================================
:install_shell_strategy
setlocal DisableDelayedExpansion
set "SS_URL=https://raw.githubusercontent.com/JRedeker/opencode-shell-strategy/master/shell_strategy.md"
set "SS_DIR=%OC_DIR%\instructions"
set "SS_FILE=%SS_DIR%\shell-strategy.md"

if not exist "%SS_DIR%" mkdir "%SS_DIR%"
curl -L -s --fail -o "%SS_FILE%" "%SS_URL%"
if errorlevel 1 (
    echo   [WARN] download failed: shell-strategy
    endlocal & set "EXITCODE=1" & exit /b 1
)

powershell -NoProfile -Command "$a='%OC_DIR%\AGENTS.md'; $f='%SS_FILE%'; $c=if(Test-Path -LiteralPath $a){Get-Content -LiteralPath $a -Raw -Encoding UTF8}else{''}; if($c -match 'OPENCODE-MANAGED:shell-strategy:START'){Write-Output 'SKIP'; exit 0}; $body=Get-Content -LiteralPath $f -Raw -Encoding UTF8; $b=@('','<!-- OPENCODE-MANAGED:shell-strategy:START -->','',$body,'','<!-- OPENCODE-MANAGED:shell-strategy:END -->'); Add-Content -LiteralPath $a -Value $b -Encoding UTF8; Write-Output 'ADDED'"
if errorlevel 1 (
    echo   [WARN] could not append shell-strategy to AGENTS.md
    endlocal & set "EXITCODE=1" & exit /b 1
)
echo   [OK] shell-strategy merged into AGENTS.md
endlocal & exit /b 0
