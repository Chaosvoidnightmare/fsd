$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:8080/")
$listener.Start()
Write-Host "Listening on http://localhost:8080/"

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $response = $context.Response
        $request = $context.Request
        
        $localPath = "c:\Users\upend\Downloads\pc-builder-guide-source\dist" + $request.Url.LocalPath.Replace("/", "\")
        if ($localPath.EndsWith("\")) { $localPath += "index.html" }
        
        if (Test-Path $localPath) {
            $bytes = [System.IO.File]::ReadAllBytes($localPath)
            
            if ($localPath.EndsWith(".css")) { $response.ContentType = "text/css" }
            elseif ($localPath.EndsWith(".js")) { $response.ContentType = "application/javascript" }
            elseif ($localPath.EndsWith(".html")) { $response.ContentType = "text/html" }
            elseif ($localPath.EndsWith(".svg")) { $response.ContentType = "image/svg+xml" }
            
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } elseif ($request.Url.LocalPath.StartsWith("/api/")) {
            $response.ContentType = "application/json"
            $mockFile = "c:\Users\upend\Downloads\pc-builder-guide-source\mock_data.json"
            if (Test-Path $mockFile) {
                $mockDataStr = Get-Content -Raw -Path $mockFile
                $mockData = $mockDataStr | ConvertFrom-Json
                
                if ($request.Url.LocalPath -match "/api/parts") {
                    $jsonStr = '{"parts": ' + ($mockData.parts | ConvertTo-Json -Depth 10 -Compress) + '}'
                } elseif ($request.Url.LocalPath -match "/api/builds") {
                    $jsonStr = '{"builds": ' + ($mockData.builds | ConvertTo-Json -Depth 10 -Compress) + '}'
                } elseif ($request.Url.LocalPath -match "/api/guides") {
                    $jsonStr = '{"guides": ' + ($mockData.guides | ConvertTo-Json -Depth 10 -Compress) + '}'
                } else {
                    $jsonStr = "{}"
                }
            } else {
                $jsonStr = "{}"
            }
            
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($jsonStr)
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $response.StatusCode = 404
        }
        $response.Close()
    }
} catch {
    Write-Host "Server stopped."
}
