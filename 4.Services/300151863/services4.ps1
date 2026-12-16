Stop-Service -Name DFSR -ErrorAction Stop; try { (Get-Service -Name DFSR).Status } finally { Start-Service -Name DFSR }; Get-Service -Name DFSR
