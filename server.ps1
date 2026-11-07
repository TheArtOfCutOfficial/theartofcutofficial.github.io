$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add('http://localhost:3000/')
$listener.Start()
Write-Host "✅ Server running at: http://localhost:3000" -ForegroundColor Green

while ($listener.IsListening) {
    try {
        $ctx = $listener.GetContext()
        $localPath = [System.Uri]::UnescapeDataString($ctx.Request.Url.LocalPath)
        if ($localPath -eq '/') { $localPath = '/index.html' }
        $filePath = "C:\Users\aneja\OneDrive\Desktop\scroll-project" + $localPath.Replace('/', '\')

        if (Test-Path $filePath -PathType Leaf) {
            $ext  = [System.IO.Path]::GetExtension($filePath).ToLower()
            $mime = switch ($ext) {
                '.html' { 'text/html; charset=utf-8' }
                '.jpg'  { 'image/jpeg' }
                '.jpeg' { 'image/jpeg' }
                '.png'  { 'image/png' }
                '.mp4'  { 'video/mp4' }
                '.webm' { 'video/webm' }
                '.js'   { 'application/javascript; charset=utf-8' }
                '.css'  { 'text/css; charset=utf-8' }
                default { 'application/octet-stream' }
            }
            $ctx.Response.ContentType = $mime
            $ctx.Response.AddHeader("Accept-Ranges", "bytes")

            $fs = [System.IO.File]::OpenRead($filePath)
            $fileLength = $fs.Length

            $rangeHeader = $ctx.Request.Headers["Range"]
            if ($rangeHeader -and ($rangeHeader -match 'bytes=(\d+)-(\d*)')) {
                $start = [int64]$matches[1]
                $end = if ($matches[2]) { [int64]$matches[2] } else { $fileLength - 1 }
                if ($end -ge $fileLength) { $end = $fileLength - 1 }
                $length = $end - $start + 1

                $ctx.Response.StatusCode = 206
                $ctx.Response.AddHeader("Content-Range", "bytes $start-$end/$fileLength")
                $ctx.Response.ContentLength64 = $length

                $fs.Seek($start, [System.IO.SeekOrigin]::Begin) | Out-Null
                $buffer = New-Object byte[] 65536
                $bytesRemaining = $length
                while ($bytesRemaining -gt 0) {
                    $toRead = [Math]::Min($bytesRemaining, $buffer.Length)
                    $read = $fs.Read($buffer, 0, $toRead)
                    if ($read -le 0) { break }
                    $ctx.Response.OutputStream.Write($buffer, 0, $read)
                    $bytesRemaining -= $read
                }
            } else {
                $ctx.Response.StatusCode = 200
                $ctx.Response.ContentLength64 = $fileLength
                $fs.CopyTo($ctx.Response.OutputStream)
            }
            $fs.Close()
        } else {
            $ctx.Response.StatusCode = 404
        }
        $ctx.Response.Close()
    } catch {
        # ignore aborted connection exceptions
    }
}
