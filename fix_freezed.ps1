# Script to fix freezed generated files with single-line getters

$freezedFiles = Get-ChildItem -Path lib -Filter *.freezed.dart -Recurse

foreach ($file in $freezedFiles) {
    $content = Get-Content $file.FullName -Raw
    
    # Replace semicolon followed by doc comment with semicolon+newline+doccomment
    $content = $content -replace ';(///)',";`n"+'$1'
    
    # Replace semicolon+space followed by type declaration with semicolon+newline+type
    $content = $content -replace ';\s+(\w+(?:<[^>]+>)?\s+get\s+\w+;)',";`n"+'$1'
    
    Set-Content -Path $file.FullName -Value $content -NoNewline
    Write-Host "Fixed: $($file.Name)"
}

Write-Host "Done fixing freezed files"
