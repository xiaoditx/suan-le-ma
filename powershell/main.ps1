# 强制控制台用 UTF-8 输入输出
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::InputEncoding  = [System.Text.Encoding]::UTF8

while ($true) {
    $input = [Console]::ReadLine()
    # EOF时返回 $null
    if ($null -eq $input) { break }

    if ($input -eq "你有没有驾照？") {
        Write-Output "有"
    } elseif ($input -eq "有就请出示驾照") {
        Write-Output "算了嘛警官"
    } else {
        break
    }
}