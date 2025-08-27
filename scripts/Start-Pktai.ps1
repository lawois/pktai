# PowerShell script to set up the environment and launch pktai

# 1. Resolve TShark Path
$tshark_path = $env:TSHARK_PATH
if (-not $tshark_path) {
    $tshark_path = Get-Command tshark -ErrorAction SilentlyContinue
}
if (-not $tshark_path) {
    $common_paths = @(
        "C:\Program Files\Wireshark\tshark.exe",
        "C:\Program Files (x86)\Wireshark\tshark.exe"
    )
    foreach ($path in $common_paths) {
        if (Test-Path $path) {
            $tshark_path = $path
            break
        }
    }
}

if ($tshark_path) {
    $env:TSHARK_PATH = $tshark_path
    Write-Host "Found TShark at: $tshark_path"
} else {
    Write-Warning "TShark not found. Please install Wireshark or set TSHARK_PATH."
}

# 2. Normalize OPENAI_BASE_URL (assuming it's for Ollama)
if ($env:OPENAI_BASE_URL -and $env:OPENAI_BASE_URL.Contains(":11434") -and -not $env:OPENAI_BASE_URL.EndsWith("/v1")) {
    $env:OPENAI_BASE_URL = "$($env:OPENAI_BASE_URL)/v1"
    Write-Host "Normalized OPENAI_BASE_URL to: $($env:OPENAI_BASE_URL)"
}

# 3. Start Ollama serve if not listening
$port_check = Test-NetConnection -ComputerName localhost -Port 11434 -ErrorAction SilentlyContinue
if ($port_check.TcpTestSucceeded -eq $false) {
    Write-Host "Ollama not detected on port 11434. Starting 'ollama serve' in the background."
    Start-Process ollama -ArgumentList "serve" -WindowStyle Hidden
} else {
    Write-Host "Ollama is already running."
}

# 4. Launch pktai
Write-Host "Launching pktai..."
pktai
