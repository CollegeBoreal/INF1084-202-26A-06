# Réseau privé du labo (SRV29 -> 172.16.29.0/24)
New-VMSwitch -Name LAB -SwitchType Internal
New-NetIPAddress -IPAddress 172.16.29.1 -PrefixLength 24 -InterfaceAlias "vEthernet (LAB)"
New-NetNat -Name LABNAT -InternalIPInterfaceAddressPrefix 172.16.29.0/24
