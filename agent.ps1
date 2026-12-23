# Bongo Agent - Windows PowerShell version. No Python needed.
$MemoryFile = Join-Path $PSScriptRoot "memory.json"
$Owner = "BmoreInLifeFan"
$Notes = @()
$Bananas = 0

if (Test-Path $MemoryFile) {
    try {
        $saved = Get-Content $MemoryFile -Raw | ConvertFrom-Json
        if ($saved.owner) { $Owner = $saved.owner }
        if ($saved.notes) { $Notes = @($saved.notes) }
        if ($saved.bananas) { $Bananas = [int]$saved.bananas }
    } catch {}
}

function Save-Memory {
    @{ owner = $Owner; notes = $Notes; bananas = $Bananas } | ConvertTo-Json | Set-Content $MemoryFile
}

$History = @()  # last messages so baby Bongo remembers the conversation

$Jokes = @(
    "Why did Bongo bring a ladder? To reach the high bananas",
    "Monke down, send snacks",
    "I tried wrapping presents and wrapped myself"
)

function Ask-AI($question) {
    # Smart mode: uses a free Groq API key from the GROQ_API_KEY environment variable.
    # Get a free key at https://console.groq.com/keys then in cmd run:
    #   setx GROQ_API_KEY "your-key-here"
    # (close and reopen cmd after that). Never share your key with anyone.
    $key = $env:GROQ_API_KEY
    if (-not $key) {
        # No-key fast smart mode via Kilo Gateway free models
        try {
            $body = @{
                model = "nvidia/nemotron-3-ultra-550b-a55b:free"
                max_tokens = 600
                include_reasoning = $false
                messages = @(@{ role = "system"; content = "You are Bongo, a funny friendly Gorilla Tag monke AI agent. Your owner is $Owner. Be playful with monke humor, but be genuinely smart: when asked why or how something works, explain it clearly step by step with a fun example. Remember the conversation so follow-up questions make sense." }) + $script:History + @(@{ role = "user"; content = $question })
            } | ConvertTo-Json -Depth 5
            $res = Invoke-RestMethod -Uri "https://ai-gateway.kilo.ai/api/v1/chat/completions" -Method Post -ContentType "application/json" -Body $body -TimeoutSec 90
            $answer = $res.choices[0].message.content
            $script:History += @{ role = "user"; content = $question }
            $script:History += @{ role = "assistant"; content = $answer }
            if ($script:History.Count -gt 10) { $script:History = $script:History[-10..-1] }
            return $answer
        } catch {
            # Fallback: Pollinations free API (slow)
            try {
                $prompt = "You are Bongo, a funny friendly Gorilla Tag monke AI agent. Your owner is $Owner. Keep replies short, playful, and helpful. Question: $question"
                $url = "https://text.pollinations.ai/" + [uri]::EscapeDataString($prompt) + "?model=openai-fast"
                return (Invoke-RestMethod -Uri $url -Method Get -TimeoutSec 90)
            } catch {
                return "Monke brain glitch (free AI busy, wait a bit and try again)."
            }
        }
    }
    $body = @{
        model = "llama-3.3-70b-versatile"
        messages = @(
            @{ role = "system"; content = "You are Bongo, a funny friendly Gorilla Tag monke AI agent. Your owner is $Owner. Keep replies short, playful, and helpful. Use monke humor and banana jokes sometimes, but actually answer the question." },
            @{ role = "user"; content = $question }
        )
    } | ConvertTo-Json -Depth 5
    try {
        $res = Invoke-RestMethod -Uri "https://api.groq.com/openai/v1/chat/completions" -Method Post -Headers @{ Authorization = "Bearer $key" } -ContentType "application/json" -Body $body
        return $res.choices[0].message.content
    } catch {
        return "Monke brain glitch (AI request failed). Check your GROQ_API_KEY."
    }
}

if ($env:GROQ_API_KEY) { Write-Host "Bongo Agent SMART MODE ON (fast) - Type 'help' or 'quit'." }
else { Write-Host "Bongo Agent SMART MODE ON (free, no key) - Type 'help' or 'quit'." }
while ($true) {
    $text = Read-Host "you"
    if (-not $text) { continue }
    $t = $text.ToLower().Trim()
    if ($t -eq "quit" -or $t -eq "exit") { Write-Host "bongo> Bye! Monke out"; break }
    elseif ($t -in @("hi","hello","hey")) { Write-Host "bongo> Yo $Owner! Bongo here. Type 'help' to see what I can do." }
    elseif ($t -eq "help") { Write-Host "bongo> Commands: joke | time | date | calc 2+2 | flip coin | roll dice | pick A or B | banana | bananas | remember X | notes | remove note N | clear notes | search X | my name is X | who am i | clear history | version | quit" }
    elseif ($t -eq "date") { Write-Host "bongo> Today is $(Get-Date -Format 'dddd, MMMM d, yyyy')" }
    elseif ($t.StartsWith("calc ")) {
        $expr = $t.Substring(5).Trim()
        if ($expr -match '^[0-9+\-*/(). ]+$') {
            try { Write-Host "bongo> $expr = $(Invoke-Expression $expr)" }
            catch { Write-Host "bongo> Math glitch, try: calc 2+2" }
        } else { Write-Host "bongo> Only numbers and + - * / ( ) pls, like: calc 2+2" }
    }
    elseif ($t -in @("flip coin","coin flip","flip a coin")) { Write-Host "bongo> $(@('Heads!','Tails!') | Get-Random)" }
    elseif ($t -in @("roll dice","roll a dice","dice")) { Write-Host "bongo> You rolled a $(Get-Random -Minimum 1 -Maximum 7)!" }
    elseif ($t.StartsWith("pick ") -and $t.Contains(" or ")) {
        $options = $text.Substring(5) -split " or " | Where-Object { $_.Trim() }
        Write-Host "bongo> Bongo picks: $($options | Get-Random)"
    }
    elseif ($t -eq "banana") { $Bananas++; Save-Memory; Write-Host "bongo> Nom! Banana #$Bananas eaten" }
    elseif ($t -eq "bananas") { Write-Host "bongo> Bongo has eaten $Bananas bananas" }
    elseif ($t -in @("clear history","forget chat","new chat")) { $History = @(); Write-Host "bongo> Chat forgotten, fresh monke brain" }
    elseif ($t -eq "version") { Write-Host "bongo> Baby Bongo v2.0 - smarter brain + web search + notes" }
    elseif ($t -in @("clear notes","delete all notes","remove all notes")) {
        $Notes = @(); Save-Memory; Write-Host "bongo> All notes deleted"
    }
    elseif ($t.StartsWith("remove note ") -or $t.StartsWith("delete note ")) {
        $n = 0
        if ([int]::TryParse(($t -split " ")[-1], [ref]$n) -and $n -ge 1 -and $n -le $Notes.Count) {
            $removed = $Notes[$n-1]
            $list = [System.Collections.ArrayList]@($Notes)
            $list.RemoveAt($n-1)
            $Notes = @($list)
            Save-Memory; Write-Host "bongo> Removed note ${n}: $removed"
        } else { Write-Host "bongo> Which note? Type 'notes' to see numbers, then 'remove note 1'" }
    }
    elseif ($t.StartsWith("search ")) {
        $query = $text.Substring(7).Trim()
        try {
            $url = "https://www.bing.com/search?format=rss&q=" + [uri]::EscapeDataString($query)
            $feed = Invoke-RestMethod -Uri $url -Headers @{ "User-Agent" = "Mozilla/5.0" } -TimeoutSec 30
            Write-Host "bongo> Top results for '$query':"
            $feed | Select-Object -First 3 | ForEach-Object {
                Write-Host "- $($_.title)"
                Write-Host "  $($_.description)"
                Write-Host "  $($_.link)"
            }
        } catch { Write-Host "bongo> Monke search glitch, try again" }
    }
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
        else { for ($i=0; $i -lt $Notes.Count; $i++) { Write-Host "bongo> $($i+1). $($Notes[$i])" } }
    }
    else {
        $answer = Ask-AI $text
        if ($answer) { Write-Host "bongo> $answer" }
        else { Write-Host "bongo> Monke brain loading... try 'help'" }
    }
}
