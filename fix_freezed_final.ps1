# Comprehensive freezed fixer - iteratively splits getters until all are on separate lines

$freezedFiles = Get-ChildItem -Path lib -Filter *.freezed.dart -Recurse

foreach ($file in $freezedFiles) {
    $content = Get-Content $file.FullName -Raw
    $changesMade = $false
    
    # Keep applying fixes until no more changes
    $maxIterations = 20
    for ($i = 0; $i < $maxIterations; $i++) {
        $beforeFix = $content
        
        # Fix 1: Split semicolon + doc comment
        $content = $content -replace ';(///)', ";`r`n`$1"
        $content = $content -replace ';(//[^/])', ";`r`n`$1"
        
        # Fix 2: Split semicolon + whitespace + type declaration (getter)
        # Match patterns like: ; String get id; or ; List<NavItem> get children;
        $content = $content -replace ';\s+(\S+(?:<[^>]+>)?\s+get\s+\w+;)', ";`r`n `$1"
        
        # Fix 3: Split getter + doc on same line
        $content = $content -replace '(get\s+\w+;)(///)', "`$1`r`n`$2"
        
        # Check if any changes were made
        if ($content -eq $beforeFix) {
            break
        }
        $changesMade = $true
    }
    
    if ($changesMade) {
        Set-Content -Path $file.FullName -Value $content -NoNewline
        Write-Host "Fixed: $($file.Name) (applied $($i+1) iterations)"
    } else {
        Write-Host "No changes needed: $($file.Name)"
    }
}

Write-Host "`nDone fixing freezed files"
