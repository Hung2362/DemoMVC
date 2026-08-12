[CmdletBinding()]
param(
    [switch]$Apply,
    [switch]$RebuildFromBackup
)

$ErrorActionPreference = 'Stop'
$OutputEncoding = New-Object System.Text.UTF8Encoding($false)
$repoRoot = (Resolve-Path $PSScriptRoot).Path

function Invoke-Git {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$GitArgs,
        [string]$StdinText
    )

    if ($PSBoundParameters.ContainsKey('StdinText')) {
        $output = $StdinText | & git -C $script:repoRoot @GitArgs
    }
    else {
        $output = & git -C $script:repoRoot @GitArgs
    }

    if ($LASTEXITCODE -ne 0) {
        throw "git $($GitArgs -join ' ') failed with exit code $LASTEXITCODE."
    }

    return $output
}

function Get-StageForPath {
    param([string]$Path)

    switch -Regex ($Path) {
        '^\.gitignore$|^rewrite-history\.ps1$|^ScaffoldingReadMe\.txt$|^Properties/' { return 1 }
        '^DemoMVC\.csproj$|^appsettings\.example\.json$' { return 2 }
        '^Controllers/HomeController\.cs$|^Models/ErrorViewModel\.cs$|^Views/Home/|^Views/Shared/Error\.cshtml$|^Views/_View(Imports|Start)\.cshtml$' { return 3 }
        '^Controllers/LessonController\.cs$|^Views/Lesson4/|^Models/Quanlysinhvien\.cs$' { return 5 }
        '^Controllers/DemoStateController\.cs$|^Views/DemoState/' { return 6 }
        '^Views/Shared/_Layout|^Views/Shared/_LoginPartial\.cshtml$|^Views/Shared/_ValidationScriptsPartial\.cshtml$|^wwwroot/' { return 7 }
        '^Models/Quanlymonhoc\.cs$|^Migrations/20260924080711_CreateStudentTable(\.Designer)?\.cs$' { return 8 }
        '^Views/Quanlysinhvien/(Create|Delete|Edit|Index2)\.cshtml$|^Migrations/20261112135500_AddQuanlymonhoc\.cs$' { return 9 }
        '^Controllers/QuanlysinhvienController\.cs$' { return 11 }
        '^Helpers/PaginatedList\.cs$|^Controllers/QuanlymonhocController\.cs$|^Views/Quanlymonhoc/|^Views/Quanlysinhvien/index\.cshtml$' { return 12 }
        '^Program\.cs$|^data/|^Areas/Identity/|^Services/EmailSender\.cs$|^Migrations/20261119071815_AddIdentity(\.Designer)?\.cs$|^Migrations/ApplicationDbContextModelSnapshot\.cs$' { return 13 }
        '^Controllers/(Permission|Role|UserRole)Controller\.cs$|^Filters/|^Helpers/ControllerActionDiscovery\.cs$|^Models/(RolePermissionsViewModel|UserRolesViewModel)\.cs$|^Views/(Permission|Role|UserRole)/' { return 14 }
        '^Controllers/ExcelImportController\.cs$|^Services/ExcelImportService\.cs$|^Views/ExcelImport/' { return 15 }
        default { return 16 }
    }
}

$milestones = @(
    @{ Date = '2026-08-12T20:15:00+07:00'; Subject = (ConvertFrom-Json '"M\u00f4i tr\u01b0\u1eddng .NET, VS Code & Extensions"'); Note = 'Project setup files and repository ignore rules.' },
    @{ Date = '2026-08-14T21:05:00+07:00'; Subject = (ConvertFrom-Json '"CI/CD, hosting/domain, kh\u1edfi t\u1ea1o .NET MVC & workflow tri\u1ec3n khai"'); Note = 'Project definition and a sanitized local-configuration template; no deployment workflow exists in the source snapshot.' },
    @{ Date = '2026-08-19T19:40:00+07:00'; Subject = (ConvertFrom-Json '"Ki\u1ebfn tr\u00fac .NET MVC"'); Note = 'MVC home and shared error/view structure.' },
    @{ Date = '2026-08-25T22:10:00+07:00'; Subject = (ConvertFrom-Json '"\u0110\u1ecbnh tuy\u1ebfn MVC, c\u1ea5u tr\u00fac URL, x\u1eed l\u00fd l\u1ed7i & [Route]"'); Note = 'No standalone route snapshot exists; current routing stays in Program.cs and is committed with final application wiring.' },
    @{ Date = '2026-09-01T20:30:00+07:00'; Subject = (ConvertFrom-Json '"G\u1eedi nh\u1eadn d\u1eef li\u1ec7u M-V-C & v\u00ed d\u1ee5 qua Model"'); Note = 'The current Lesson4 form/controller and its model.' },
    @{ Date = '2026-09-08T21:20:00+07:00'; Subject = (ConvertFrom-Json '"Qu\u1ea3n l\u00fd tr\u1ea1ng th\u00e1i: ViewBag, ViewData, TempData"'); Note = 'DemoState controller and view.' },
    @{ Date = '2026-09-09T22:00:00+07:00'; Subject = (ConvertFrom-Json '"Layout, t\u00edch h\u1ee3p Bootstrap 5 & t\u00e1ch CSS"'); Note = 'Shared layout, site assets, Bootstrap and jQuery libraries.' },
    @{ Date = '2026-09-15T20:45:00+07:00'; Subject = (ConvertFrom-Json '"K\u1ebft n\u1ed1i CSDL, Entities, Migrations & CRUD c\u01a1 b\u1ea3n"'); Note = 'Current business entity and initial student migration artifacts.' },
    @{ Date = '2026-09-24T19:55:00+07:00'; Subject = (ConvertFrom-Json '"\u00d4n t\u1eadp & m\u1edf r\u1ed9ng CRUD"'); Note = 'Subject migration and conventional student CRUD views.' },
    @{ Date = '2026-10-19T21:35:00+07:00'; Subject = (ConvertFrom-Json '"CRUD n\u00e2ng cao: kh\u00f3a ngo\u1ea1i (Sinh vi\u00ean - Khoa HUMG), sinh m\u00e3 SV t\u1ef1 \u0111\u1ed9ng"'); Note = 'No Khoa/HUMG foreign-key entity or automatic student-code implementation is present in the current source tree; this is a documentation-only milestone.' },
    @{ Date = '2026-11-09T20:20:00+07:00'; Subject = (ConvertFrom-Json '"Vi\u1ebft l\u1ea1i CRUD d\u00f9ng Modal + Ajax"'); Note = 'Current student AJAX controller; the current paginated-list helper is added in the next milestone.' },
    @{ Date = '2026-11-11T22:15:00+07:00'; Subject = (ConvertFrom-Json '"Ph\u00e2n trang & t\u00ecm ki\u1ebfm cho t\u1ea5t c\u1ea3 c\u00e1c trang"'); Note = 'Pagination helper, subject list and the final student AJAX view.' },
    @{ Date = '2026-11-17T21:00:00+07:00'; Subject = (ConvertFrom-Json '"X\u00e1c th\u1ef1c & u\u1ef7 quy\u1ec1n: Identity, t\u00e0i kho\u1ea3n m\u1eb7c \u0111\u1ecbnh, c\u1ea5u h\u00ecnh email"'); Note = 'Identity area, current data context, email sender and identity migration/seeding.' },
    @{ Date = '2026-11-24T20:50:00+07:00'; Subject = (ConvertFrom-Json '"CRUD Role, g\u00e1n Role & ph\u00e2n quy\u1ec1n \u0111\u1ed9ng theo action/controller"'); Note = 'Role management, user-role assignment and dynamic permission components.' },
    @{ Date = '2026-12-01T21:40:00+07:00'; Subject = (ConvertFrom-Json '"Import Excel cho c\u00e1c b\u1ea3ng (tr\u1eeb b\u1ea3ng Identity) + x\u00e1c nh\u1eadn ghi \u0111\u00e8/b\u1ed5 sung"'); Note = 'Excel import controller, service and view. The parent-folder role.xlsx is not required by the application source.' },
    @{ Date = '2026-12-08T19:30:00+07:00'; Subject = (ConvertFrom-Json '"Ho\u00e0n thi\u1ec7n ki\u1ec3m tra & thi k\u1ebft th\u00fac h\u1ecdc ph\u1ea7n"'); Note = 'Final application wiring and any remaining tracked source files.' }
)

$branch = (Invoke-Git @('branch', '--show-current') | Select-Object -First 1).Trim()
if ($branch -ne 'main') {
    throw "Run this script with main checked out; current branch is '$branch'."
}

$initialMain = (Invoke-Git @('rev-parse', 'refs/heads/main') | Select-Object -First 1).Trim()
$originMain = (Invoke-Git @('rev-parse', '--verify', 'refs/remotes/origin/main') | Select-Object -First 1).Trim()

$null = & git -C $repoRoot show-ref --verify --quiet refs/heads/backup-main-before-rewrite
if ($LASTEXITCODE -ne 0) {
    throw 'Required local backup-main-before-rewrite branch was not found.'
}
$backupHash = (Invoke-Git @('rev-parse', 'refs/heads/backup-main-before-rewrite') | Select-Object -First 1).Trim()
$sourceCommit = $initialMain
if ($RebuildFromBackup) {
    if ($originMain -ne $backupHash -or $initialMain -eq $originMain) {
        throw '-RebuildFromBackup requires origin/main to equal the backup and local main to be rewritten.'
    }
    if ((Invoke-Git @('rev-list', '--count', 'main') | Select-Object -First 1).Trim() -ne '16') {
        throw '-RebuildFromBackup requires the current local main to contain exactly 16 commits.'
    }
    $sourceCommit = $backupHash
}
elseif ($initialMain -ne $originMain) {
    throw 'Local main differs from origin/main. Reconcile or review that divergence before rewriting.'
}

$allowedPending = @('.gitignore', 'appsettings.example.json', 'rewrite-history.ps1')
$pending = @(Invoke-Git @('status', '--porcelain', '--untracked-files=all'))
foreach ($line in $pending) {
    if ($line.Length -lt 4) {
        throw "Unexpected Git status output: $line"
    }
    $path = $line.Substring(3).Trim('"')
    if ($allowedPending -notcontains $path) {
        throw "Uncommitted work outside the rewrite inputs was found: $path"
    }
}

$originalIndexFile = $env:GIT_INDEX_FILE
$originalAuthorDate = $env:GIT_AUTHOR_DATE
$originalCommitterDate = $env:GIT_COMMITTER_DATE
$temporaryIndex = Join-Path $env:TEMP ("demomvc-rewrite-index-{0}" -f [Guid]::NewGuid().ToString('N'))

try {
    $env:GIT_INDEX_FILE = $temporaryIndex
    $null = Invoke-Git @('read-tree', '--empty')

    $sourcePaths = @(Invoke-Git @('ls-tree', '-r', '--name-only', $sourceCommit) | ForEach-Object { "$_".Replace('\', '/') })
    $sourcePaths += $allowedPending
    $sourcePaths = @($sourcePaths | Sort-Object -Unique | Where-Object {
        $_ -notmatch '(^|/)(bin|obj|\.vs)/' -and
        $_ -notmatch '(^|/)[^/]+\.user$' -and
        ($_ -notmatch '^appsettings(?:\.[^/]+)?\.json$' -or $_ -eq 'appsettings.example.json') -and
        $_ -notmatch '(^|/)secrets[^/]*\.json$' -and
        $_ -notmatch '(^|/)[^/]+\.secrets\.json$' -and
        $_ -notmatch '(^|/)\.env(?:\.[^/]*)?$' -and
        $_ -notmatch '\.(pfx|key)$'
    })

    $initialTreeEntries = @{}
    foreach ($line in (Invoke-Git @('ls-tree', '-r', $sourceCommit))) {
        $separator = $line.IndexOf("`t")
        $metadata = $line.Substring(0, $separator).Split(' ')
        $path = $line.Substring($separator + 1).Replace('\', '/')
        $initialTreeEntries[$path] = @{
            Mode = $metadata[0]
            Object = $metadata[2]
        }
    }

    $expectedPaths = @($sourcePaths | Sort-Object -Unique)
    $parent = $null
    $createdCommits = @()

    for ($index = 0; $index -lt $milestones.Count; $index++) {
        $number = $index + 1
        $milestone = $milestones[$index]
        $paths = @($sourcePaths | Where-Object { (Get-StageForPath $_) -eq $number })
        $newPaths = @()
        foreach ($path in $paths) {
            if ($initialTreeEntries.ContainsKey($path)) {
                $entry = $initialTreeEntries[$path]
                $cacheInfo = '{0},{1},{2}' -f $entry.Mode, $entry.Object, $path
                $null = Invoke-Git @('update-index', '--add', '--cacheinfo', $cacheInfo)
            }
            else {
                $newPaths += $path
            }
        }
        if ($newPaths.Count -gt 0) {
            $null = Invoke-Git (@('add', '--') + $newPaths)
        }

        $tree = (Invoke-Git @('write-tree') | Select-Object -First 1).Trim()
        $commitArgs = @('commit-tree', $tree)
        if ($parent) {
            $commitArgs += @('-p', $parent)
        }

        $env:GIT_AUTHOR_DATE = $milestone.Date
        $env:GIT_COMMITTER_DATE = $milestone.Date
        $message = "{0}`n`n{1}" -f $milestone.Subject, $milestone.Note
        $commit = (Invoke-Git $commitArgs $message | Select-Object -First 1).Trim()
        $parent = $commit
        $createdCommits += $commit
        Write-Host ("{0:D2}/16 {1} {2} file(s) -> {3}" -f $number, $milestone.Date, $paths.Count, $commit.Substring(0, 10))
    }

    $newMain = $parent
    $actualPaths = @(Invoke-Git @('ls-tree', '-r', '--name-only', $newMain) | ForEach-Object { "$_".Replace('\', '/') } | Sort-Object -Unique)
    if (Compare-Object -ReferenceObject $expectedPaths -DifferenceObject $actualPaths) {
        throw 'Final commit tree does not match the selected source file list; main was not changed.'
    }

    if (-not $Apply) {
        Write-Host ''
        Write-Host 'Preview only: no branch was updated. Re-run with -Apply to move local main.'
        Write-Host ("Proposed main: {0}" -f $newMain)
        return
    }

    $currentBackupHash = (Invoke-Git @('rev-parse', 'refs/heads/backup-main-before-rewrite') | Select-Object -First 1).Trim()
    if ($currentBackupHash -ne $backupHash) {
        throw 'The backup branch changed during the operation; main was not updated.'
    }
    $currentOriginMain = (Invoke-Git @('rev-parse', 'refs/remotes/origin/main') | Select-Object -First 1).Trim()
    if ($currentOriginMain -ne $originMain) {
        throw 'origin/main changed during the operation; main was not updated.'
    }

    $null = Invoke-Git @('update-ref', 'refs/heads/main', $newMain, $initialMain)
    $temporaryIndexForReset = $env:GIT_INDEX_FILE
    Remove-Item Env:GIT_INDEX_FILE -ErrorAction SilentlyContinue
    try {
        $null = Invoke-Git @('reset', '--mixed', $newMain)
    }
    finally {
        if ($null -eq $temporaryIndexForReset) { Remove-Item Env:GIT_INDEX_FILE -ErrorAction SilentlyContinue } else { $env:GIT_INDEX_FILE = $temporaryIndexForReset }
    }
    $finalBackupHash = (Invoke-Git @('rev-parse', 'refs/heads/backup-main-before-rewrite') | Select-Object -First 1).Trim()
    if ($finalBackupHash -ne $backupHash) {
        throw 'Backup ref verification failed after updating main.'
    }

    Write-Host ''
    Write-Host 'Local main was rewritten. No push was performed.'
    Write-Host 'Review before pushing:'
    Write-Host '  git log --stat --graph --oneline'
    Write-Host '  git diff backup-main-before-rewrite main --stat'
    Write-Host 'When satisfied, push explicitly:'
    Write-Host '  git push --force-with-lease origin main'
}
finally {
    if (Test-Path $temporaryIndex) {
        Remove-Item -LiteralPath $temporaryIndex -Force
    }
    if ($null -eq $originalIndexFile) { Remove-Item Env:GIT_INDEX_FILE -ErrorAction SilentlyContinue } else { $env:GIT_INDEX_FILE = $originalIndexFile }
    if ($null -eq $originalAuthorDate) { Remove-Item Env:GIT_AUTHOR_DATE -ErrorAction SilentlyContinue } else { $env:GIT_AUTHOR_DATE = $originalAuthorDate }
    if ($null -eq $originalCommitterDate) { Remove-Item Env:GIT_COMMITTER_DATE -ErrorAction SilentlyContinue } else { $env:GIT_COMMITTER_DATE = $originalCommitterDate }
}
