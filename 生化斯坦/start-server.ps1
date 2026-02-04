# HTTP Server for Cultivation Sect Simulator
param(
    [int]$Port = 8000,
    [string]$Directory = "."
)

# Check if port is occupied
function Test-Port {
    param($Port)
    try {
        $tcpClient = New-Object System.Net.Sockets.TcpClient
        $tcpClient.Connect("localhost", $Port)
        $tcpClient.Close()
        return $true
    }
    catch {
        return $false
    }
}

# Try different port if occupied
if (Test-Port -Port $Port) {
    Write-Host "Port $Port is occupied, trying port 8001..." -ForegroundColor Red
    $Port = 8001
    if (Test-Port -Port $Port) {
        Write-Host "Port 8001 is also occupied, please specify another port" -ForegroundColor Red
        exit 1
    }
}

# Get current directory
$CurrentDir = Resolve-Path $Directory

# Create HTTP listener
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Start()

Write-Host "Server started successfully!" -ForegroundColor Green
Write-Host "URL: http://localhost:$Port" -ForegroundColor Cyan
Write-Host "Directory: $CurrentDir" -ForegroundColor Cyan
Write-Host "Game: http://localhost:$Port/index.html" -ForegroundColor Yellow
Write-Host "Press Ctrl+C to stop server" -ForegroundColor Red
Write-Host ("-" * 50) -ForegroundColor Gray

# Auto open browser after 2 seconds
$openBrowser = {
    Start-Process "http://localhost:$Port/index.html"
}
$job = Start-Job -ScriptBlock $openBrowser
Wait-Job $job -Timeout 2
Remove-Job $job -Force

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        # Get requested URL
        $url = $request.Url.LocalPath
        if ($url -eq "/") {
            $url = "/index.html"
        }
        
        # Build file path
        $filePath = Join-Path $CurrentDir $url.TrimStart('/')
        
        # Set MIME type
        $contentType = "text/plain"
        $extension = [System.IO.Path]::GetExtension($filePath)
        switch ($extension) {
            ".html" { $contentType = "text/html" }
            ".js" { $contentType = "application/javascript" }
            ".css" { $contentType = "text/css" }
            ".json" { $contentType = "application/json" }
            ".png" { $contentType = "image/png" }
            ".jpg" { $contentType = "image/jpeg" }
            ".gif" { $contentType = "image/gif" }
            ".svg" { $contentType = "image/svg+xml" }
            ".ico" { $contentType = "image/x-icon" }
        }
        
        # Add CORS headers
        $response.Headers.Add("Access-Control-Allow-Origin", "*")
        $response.Headers.Add("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        $response.Headers.Add("Access-Control-Allow-Headers", "Content-Type")
        
        try {
            if (Test-Path $filePath -PathType Leaf) {
                # Read file content
                $content = [System.IO.File]::ReadAllBytes($filePath)
                $response.ContentLength64 = $content.Length
                $response.ContentType = $contentType
                $response.OutputStream.Write($content, 0, $content.Length)
                
                # Log access
                $timestamp = Get-Date -Format "HH:mm:ss"
                Write-Host "[$timestamp] GET $url" -ForegroundColor Gray
            }
            else {
                # File not found
                $errorContent = [System.Text.Encoding]::UTF8.GetBytes("<h1>404 Not Found</h1><p>File not found: $url</p>")
                $response.StatusCode = 404
                $response.ContentType = "text/html"
                $response.ContentLength64 = $errorContent.Length
                $response.OutputStream.Write($errorContent, 0, $errorContent.Length)
                
                $timestamp = Get-Date -Format "HH:mm:ss"
                Write-Host "[$timestamp] 404 $url" -ForegroundColor Red
            }
        }
        catch {
            # Server error
            $errorContent = [System.Text.Encoding]::UTF8.GetBytes("<h1>500 Server Error</h1><p>Internal server error</p>")
            $response.StatusCode = 500
            $response.ContentType = "text/html"
            $response.ContentLength64 = $errorContent.Length
            $response.OutputStream.Write($errorContent, 0, $errorContent.Length)
            
            $timestamp = Get-Date -Format "HH:mm:ss"
            Write-Host "[$timestamp] 500 $url" -ForegroundColor Red
        }
        
        $response.Close()
    }
}
catch {
    Write-Host "Server error: $($_.Exception.Message)" -ForegroundColor Red
}
finally {
    $listener.Stop()
    Write-Host "Server stopped" -ForegroundColor Red
}
