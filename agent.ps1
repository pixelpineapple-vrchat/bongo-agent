# Bongo Agent - Windows PowerShell version. No Python needed.
$MemoryFile = Join-Path $PSScriptRoot "memory.json"
$Owner = "BmoreInLifeFan"
$Notes = @()

if (Test-Path $MemoryFile) {
    try {
        $saved = Get-Content $MemoryFile -Raw | ConvertFrom-Json
        if ($saved.owner) { $Owner = $saved.owner }
        if ($saved.notes) { $Notes = @($saved.notes) }
    } catch {}
}

function Save-Memory {
    @{ owner = $Owner; notes = $Notes } | ConvertTo-Json | Set-Content $MemoryFile
}

$Jokes = @(
    "Why did Bongo bring a ladder? To reach the high bananas",
    "Monke down, send snacks",
    "I tried wrapping presents and wrapped myself"
)

Write-Host "Bongo Agent - Type 'help' or 'quit'."
while ($true) {
    $text = Read-Host "you"
    if (-not $text) { continue }
    $t = $text.ToLower().Trim()
    if ($t -eq "quit" -or $t -eq "exit") { Write-Host "bongo> Bye! Monke out"; break }
    elseif ($t -in @("hi","hello","hey")) { Write-Host "bongo> Yo $Owner! Bongo here. Type 'help' to see what I can do." }
    elseif ($t -eq "help") { Write-Host "bongo> Commands: joke | time | remember X | notes | who am i | quit" }
    elseif ($t -eq "joke") { Write-Host "bongo> $($Jokes | Get-Random)" }
    elseif ($t -eq "time") { Write-Host "bongo> It's $(Get-Date -Format 'h:mm tt on dddd, MMMM d')" }
    elseif ($t -eq "who am i") { Write-Host "bongo> You're $Owner" }
    elseif ($t.StartsWith("my name is ")) {
        $Owner = $text.Substring(11).Trim(); Save-Memory
        Write-Host "bongo> Got it, I'll remember you, $Owner"
    }
    elseif ($t.StartsWith("remember ")) {
        $note = $text.Substring(9).Trim(); $Notes += $note; Save-Memory
        Write-Host "bongo> Saved: $note"
    }
    elseif ($t -eq "notes") {
        if ($Notes.Count -eq 0) { Write-Host "bongo> No notes yet. Try: remember buy bananas" }
        else { $Notes | ForEach-Object { Write-Host "bongo> - $_" } }
    }
    else { Write-Host "bongo> Monke brain loading... try 'help'" }
}
