#Requires -Version 5.1
# setup-backlog.ps1 — interactive Guild Backlog.md backend setup
# Usage: .\setup-backlog.ps1 -RepoRoot <path> [-NonInteractive] [-SkillsDir <path>]
#   -RepoRoot   absolute path to the repository root (required)

param(
    [Parameter(Mandatory=$true)]
    [string]$RepoRoot,
    [switch]$NonInteractive,
    [string]$SkillsDir
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillRoot = Split-Path -Parent $ScriptDir
$AssetsDir = Join-Path $SkillRoot "assets\skills"

# ── Prereq check ─────────────────────────────────────────────────────────────

if (-not (Get-Command backlog -ErrorAction SilentlyContinue)) {
    Write-Error "Error: backlog CLI is required.`n  Install: npm i -g backlog.md`n       or: bun add -g backlog.md`n       or: brew install backlog-md"
    exit 1
}

# ── Skills directory ─────────────────────────────────────────────────────────

if (-not $NonInteractive -and -not $SkillsDir) {
    Write-Host ""
    Write-Host "Guild Backlog.md Setup"
    Write-Host "──────────────────────────────────"
    Write-Host ""
    $input = Read-Host "Skills directory [.github/skills]"
    $SkillsDir = if ($input) { $input } else { ".github/skills" }
} elseif (-not $SkillsDir) {
    $SkillsDir = if ($env:GUILD_SKILLS_DIR) { $env:GUILD_SKILLS_DIR } else { ".github/skills" }
}

$SkillsAbs = Join-Path $RepoRoot $SkillsDir

# ── Check / offer init ────────────────────────────────────────────────────────

$backlogFound = (Test-Path (Join-Path $RepoRoot "backlog")) -or
                (Test-Path (Join-Path $RepoRoot ".backlog")) -or
                (Test-Path (Join-Path $RepoRoot "backlog.config.yml"))

if (-not $NonInteractive -and -not $backlogFound) {
    Write-Host ""
    $doInit = Read-Host "No backlog/ directory found. Run 'backlog init' now? [Y/n]"
    if ($doInit -notmatch '^[Nn]') {
        $defaultName = Split-Path -Leaf $RepoRoot
        $projName = Read-Host "  Project name [$defaultName]"
        if (-not $projName) { $projName = $defaultName }
        Write-Host ""
        Push-Location $RepoRoot
        try { backlog init $projName }
        finally { Pop-Location }
    } else {
        Write-Host "  Skipped. Run 'backlog init' manually before using the skill."
    }
}

# ── Install skill ─────────────────────────────────────────────────────────────

Write-Host "`nInstalling backlog-md skill..."
$dest = Join-Path $SkillsAbs "backlog-md\SKILL.md"
$destDir = Split-Path $dest
New-Item -ItemType Directory -Path $destDir -Force | Out-Null
$existed = Test-Path $dest
Copy-Item (Join-Path $AssetsDir "backlog-md\SKILL.md") $dest -Force
if ($existed) {
    Write-Host "  replaced $SkillsDir\backlog-md\SKILL.md"
} else {
    Write-Host "  copied   $SkillsDir\backlog-md\SKILL.md"
}

# ── Done ─────────────────────────────────────────────────────────────────────

Write-Host "`nDone. Add the installed skill to your AGENTS.md:"
Write-Host ""
Write-Host "  `"skills`": [`"$SkillsDir/backlog-md`"]"
Write-Host ""
Write-Host "For memory and inbox, run: .\setup-markdown.ps1 -RepoRoot $RepoRoot"
Write-Host ""
Write-Host "Backlog.md quick reference:"
Write-Host "  backlog task list --plain        # see all tasks"
Write-Host "  backlog task create `"Title`"      # create a task"
Write-Host "  backlog board                    # Kanban board"
Write-Host "  backlog browser                  # browser UI (port 6420)"
Write-Host ""
