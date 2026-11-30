# Création d'une VM Gen2 et déploiement de Windows Server 2022 par DISM dans le VHDX
# Usage : .\02-creer-vm.ps1 -Nom DC300160504 -RamGB 4
param([string]$Nom = "DC300160504", [int]$RamGB = 4)
New-Item -ItemType Directory -Path C:\VMs -Force | Out-Null
New-VM -Name $Nom -Generation 2 -MemoryStartupBytes ($RamGB * 1GB) -NewVHDPath "C:\VMs\$Nom.vhdx" -NewVHDSizeBytes 60GB -SwitchName LAB
Set-VMProcessor -VMName $Nom -Count 2
$idx = 2   # Windows Server 2022 Standard Evaluation (Desktop Experience)
$vhd = "C:\VMs\$Nom.vhdx"
Mount-VHD -Path $vhd; $n = (Get-VHD -Path $vhd).DiskNumber
Set-Disk -Number $n -IsOffline $false -ErrorAction SilentlyContinue
Initialize-Disk -Number $n -PartitionStyle GPT
New-Partition -DiskNumber $n -Size 260MB -GptType '{c12a7328-f81f-11d2-ba4b-00a0c93ec93b}' -DriveLetter S | Out-Null
Format-Volume -DriveLetter S -FileSystem FAT32 -NewFileSystemLabel System -Confirm:$false | Out-Null
New-Partition -DiskNumber $n -Size 16MB -GptType '{e3c9e316-0b5c-4db8-817d-f92df00215ae}' | Out-Null
New-Partition -DiskNumber $n -UseMaximumSize -DriveLetter W | Out-Null
Format-Volume -DriveLetter W -FileSystem NTFS -NewFileSystemLabel Windows -Confirm:$false | Out-Null
dism /Apply-Image /ImageFile:D:\sources\install.wim /Index:$idx /ApplyDir:W:\
bcdboot W:\Windows /s S: /f UEFI
Dismount-VHD -Path $vhd
Set-VMFirmware -VMName $Nom -FirstBootDevice (Get-VMHardDiskDrive -VMName $Nom)
Start-VM -Name $Nom
vmconnect.exe localhost $Nom
