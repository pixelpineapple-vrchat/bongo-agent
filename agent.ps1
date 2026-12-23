# Bongo Agent - Windows PowerShell version. No Python needed.
$MemoryFile = Join-Path $PSScriptRoot "memory.json"
$Owner = "BmoreInLifeFan"
$Notes = @()
$Bananas = 0
$TagRounds = 0; $TagScore = 0; $Inventory = @{}; $Guess = $null; $GuessTries = 0

if (Test-Path $MemoryFile) {
    try {
        $saved = Get-Content $MemoryFile -Raw | ConvertFrom-Json
        if ($saved.owner) { $Owner = $saved.owner }
        if ($saved.notes) { $Notes = @($saved.notes) }
        if ($saved.bananas) { $Bananas = [int]$saved.bananas }
        if ($saved.inventory) { $saved.inventory.PSObject.Properties | ForEach-Object { $Inventory[$_.Name] = [int]$_.Value } }
    } catch {}
}

function Save-Memory {
    @{ owner = $Owner; notes = $Notes; bananas = $Bananas; inventory = $Inventory } | ConvertTo-Json | Set-Content $MemoryFile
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
                max_tokens = 2000
                include_reasoning = $false
                messages = @(@{ role = "system"; content = "You are Bongo, a funny friendly Gorilla Tag monke AI agent. Your owner is $Owner. Think like the smartest human alive: reason carefully step by step in your head, check your own answer for mistakes before replying, use logic, math and science correctly, connect ideas, and solve hard problems. But talk clean and simple: short plain-text replies, no markdown, no bold, no headings, no extra details. Only explain step by step when asked why or how. If unsure, say so. Remember the conversation so follow-ups make sense." }) + $script:History + @(@{ role = "user"; content = $question })
            } | ConvertTo-Json -Depth 5
            $res = Invoke-RestMethod -Uri "https://ai-gateway.kilo.ai/api/v1/chat/completions" -Method Post -ContentType "application/json" -Body $body -TimeoutSec 90
            $answer = $res.choices[0].message.content
            $script:History += @{ role = "user"; content = $question }
            $script:History += @{ role = "assistant"; content = $answer }
            if ($script:History.Count -gt 20) { $script:History = $script:History[-20..-1] }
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
    elseif ($t -eq "help") { Write-Host "bongo> Commands: joke | time | date | calc 2+2 | flip coin | roll dice | pick A or B | banana | bananas | remember X | notes | remove note N | clear notes | search X | my name is X | who am i | clear history | version | play tag | play minecraft | mine | inventory | build | make vr game | draw banana | draw big banana | guess game | story | quit" }
    elseif ($t -in @("play tag","play gorilla tag","tag")) { $TagRounds = 3; $TagScore = 0; Write-Host "bongo> TAG GAME! Bongo is running! 3 rounds - type left, right, or straight to chase him!" }
    elseif ($t -in @("left","right","straight") -and $TagRounds -gt 0) {
        $TagRounds--; $went = @("left","right","straight") | Get-Random
        if ($t -eq $went) { $TagScore++; Write-Host "bongo> TAGGED! Bongo went $went and you caught him!" }
        else { Write-Host "bongo> Missed! Bongo went $went, you went $t!" }
        if ($TagRounds -eq 0) { Write-Host "bongo> Game over! You tagged Bongo $TagScore/3 times! Type 'play tag' to go again." }
        else { Write-Host "bongo> $TagRounds rounds left - left, right, or straight?" }
    }
    elseif ($t -in @("play minecraft","minecraft")) { Write-Host "bongo> MINECRAFT MINI! Type 'mine' to mine blocks, 'inventory' to see them, 'build' to build!" }
    elseif ($t -eq "mine") {
        $block = @("dirt","stone","wood","coal","iron","gold","diamond","banana") | Get-Random
        if (-not $Inventory.ContainsKey($block)) { $Inventory[$block] = 0 }
        $Inventory[$block]++; Save-Memory
        Write-Host "bongo> You mined $block! (type 'mine' again or 'inventory')"
    }
    elseif ($t -eq "inventory") {
        if ($Inventory.Count -eq 0) { Write-Host "bongo> Inventory empty! Type 'mine' to get blocks" }
        else { $Inventory.GetEnumerator() | ForEach-Object { Write-Host "bongo> - $($_.Key): $($_.Value)" } }
    }
    elseif ($t -eq "build") {
        $total = ($Inventory.Values | Measure-Object -Sum).Sum
        if ($total -lt 5) { Write-Host "bongo> You need 5 blocks to build, you have $total. Keep mining" }
        else { $Inventory = @{}; Save-Memory; Write-Host "bongo> You built a $(@('banana house','monke treehouse','diamond castle','gorilla cave') | Get-Random) with $total blocks!" }
    }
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
    elseif ($t.StartsWith("pick ") -and -not $t.Contains(" or ")) { Write-Host "bongo> Try: pick pizza or burgers" }
    elseif ($t.StartsWith("pick ") -and $t.Contains(" or ")) {
        $options = $text.Substring(5) -split " or " | Where-Object { $_.Trim() }
        Write-Host "bongo> Bongo picks: $($options | Get-Random)"
    }
    elseif ($t -eq "banana") { $Bananas++; Save-Memory; Write-Host "bongo> Nom! Banana #$Bananas eaten" }
    elseif ($t -eq "bananas") { Write-Host "bongo> Bongo has eaten $Bananas bananas" }
    elseif ($t -in @("clear history","forget chat","new chat")) { $History = @(); Write-Host "bongo> Chat forgotten, fresh monke brain" }
    elseif ($t -eq "version") { Write-Host "bongo> Baby Bongo v4.0 max brain - smarter brain + web search + notes" }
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

    elseif ($t -in @("make vr game","make vr project","create vr game","vr game")) {
        $folder = Join-Path $PSScriptRoot "vr-game"
        New-Item -ItemType Directory -Force -Path $folder | Out-Null
        $html = @'
<!DOCTYPE html>
<html><head><meta charset="utf-8"><title>Bongo VR Tag</title>
<script src="https://aframe.io/releases/1.5.0/aframe.min.js"></script></head>
<body>
<a-scene background="color: #87CEEB">
  <a-plane rotation="-90 0 0" width="30" height="30" color="#7CFC00"></a-plane>
  <a-box position="0 1 -5" color="#FFD700" animation="property: rotation; to: 0 360 0; loop: true; dur: 4000"></a-box>
  <a-sphere position="3 1.5 -6" radius="0.7" color="brown"></a-sphere>
  <a-text value="BONGO VR TAG - catch the banana box!" position="-2 3 -6" color="black"></a-text>
  <a-entity camera look-controls wasd-controls position="0 1.6 0"></a-entity>
</a-scene>
</body></html>
'@
        Set-Content (Join-Path $folder "index.html") $html
        Set-Content (Join-Path $folder "README.md") "# Bongo VR Tag`n`nOpen index.html in your Quest browser and tap the VR button."
        Write-Host "bongo> VR game created in folder 'vr-game'! Open vr-game/index.html in your Quest browser and tap the VR button!"
    }

    elseif ($t.StartsWith("draw big ")) {
        $what = $t.Substring(9).Trim()
        $art = @{
            banana = @("......YY........",".....YYY........","....YY.Y........","...YY...Y.......","..YY.....Y......","..YY......Y.....","...YY......Y....","....YYY.....Y...","......YYYYYY....","........YYYY....")
            heart = @("..RRR...RRR..",".RRRRR.RRRRR.","RRRRRRRRRRRRR","RRRRWRRRRRRRR",".RRRRRRRRRRR.","..RRRRRRRRR..","...RRRRRRR...","....RRRRR....",".....RRR.....","......R......")
            monke = @("...OOOOOO...","..OOOOOOOO..",".OOOWWWOOOO.",".OWKWWWWKWO.",".OWWWWWWWWO.","..OWWKKWWO..","...OOOOOO...","..GGGGGGGG..",".GGGGGGGGGG.","..GG....GG..")
            star = @(".....YY.....",".....YY.....","....YYYY....","YYYYYYYYYYYY",".YYYYYYYYYY.","..YYYYYYYY..","...YY..YY...","..YY....YY..",".YY......YY.")
        }
        $grid = $art[$what]
        if (-not $grid) {
            $ans = Ask-AI "Make pixel art of: $what. Reply ONLY a grid, 24 columns wide, 14 rows. Use ONLY these letters: R=red B=blue Y=yellow W=white K=black G=green O=orange P=pink .=background. No words, no explanation, just the grid lines."
            $grid = $ans -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^[RBYWKGOP.]+$' }
        }
        $colors = @{ R="Red"; B="Blue"; Y="Yellow"; W="White"; K="Black"; G="Green"; O="DarkYellow"; P="Magenta"; "."="DarkGray" }
        foreach ($row in $grid) {
            foreach ($ch in $row.ToCharArray()) {
                $c = $colors[[string]$ch]; if (-not $c) { $c = "Gray" }
                Write-Host -NoNewline -ForegroundColor $c $(if ($ch -eq '.') { "0" } else { "@" })
            }
            Write-Host ""
        }
    }
    elseif ($t.StartsWith("draw ")) {
        $what = $t.Substring(5).Trim()
        switch ($what) {
            "banana" { Write-Host "bongo>    __`n  /  |`n |   |`n  \  |`n   \ |`n    \|" }
            "monke"  { Write-Host "bongo>   /\_/\`n ( o.o )`n  > ^ <" }
            "tree"   { Write-Host "bongo>     *`n    ***`n   *****`n  *******`n     |" }
            "house"  { Write-Host "bongo>    /\`n   /  \`n  /____\`n  | [] |`n  |____|" }
            "rocket" { Write-Host "bongo>    /\`n   |  |`n   |  |`n  /|  |\`n   |__|" }
            default  { Write-Host "bongo> $(Ask-AI "Draw a simple ASCII art picture of: $what. ONLY the picture made of symbols. No words, no letters, no labels, no explanation. Max 12 lines.")" }
        }
    }

    elseif ($t -in @("left","right","straight")) { Write-Host "bongo> Type 'play tag' first, then chase me!" }
    elseif ($t -in @("guess game","play guess","guessing game")) { $Guess = Get-Random -Minimum 1 -Maximum 21; $GuessTries = 0; Write-Host "bongo> I'm thinking of a number 1-20. Type a number to guess!" }
    elseif ($null -ne $Guess -and $t -match '^\d+$') {
        $GuessTries++; $n = [int]$t
        if ($n -eq $Guess) { Write-Host "bongo> CORRECT! It was $n! You got it in $GuessTries tries"; $Guess = $null }
        elseif ($n -lt $Guess) { Write-Host "bongo> Higher!" } else { Write-Host "bongo> Lower!" }
    }
    elseif ($t -eq "story") { Write-Host "bongo> $(@('Once Bongo climbed a giant tree, got stuck, and ate 10 bananas waiting for rescue. The end','Baby Bongo typed so fast his keyboard caught fire. He put it out with banana juice. The end','Bongo raced a reindeer, lost, then won a rematch by swinging through the trees. The end') | Get-Random)" }
    else {
        $answer = Ask-AI $text
        if ($answer) { Write-Host "bongo> $answer" }
        else { Write-Host "bongo> Monke brain loading... try 'help'" }
    }
}
