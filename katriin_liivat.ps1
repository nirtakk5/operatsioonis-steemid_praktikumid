#$nr:    küsimuse number
#$param: mis parameetriga tegemist (võimalikult lühidalt)
#$sisu:  väljastatav sisu

# Defineerime abifunktsiooni, mis vormindab kõik tulemused ühtemoodi
# ning saadab need korraga nii ekraanile (Write-Output) kui ka faili (Out-File).
function valjasta {
    param ($nr, $param, $sisu)
    $fail = ".\katriin_liivat.out.txt"          # Väljundfaili asukoht ja nimi
    $aeg = Get-Date -Format "HH:mm:ss.fff"      # Täpne kellaaeg millisekunditega
    
    # Kontrollime, kas sisu on tühi ($null), massiiv (Object[]) või üksik tekst/number
    if ($sisu -eq $null) {
        $rida = "$nr.`t$aeg`t${param}:`tNULL"
        Write-Output $rida
        $rida | Out-File -FilePath $fail -Append # -Append lisab rea faili lõppu, mitte ei kirjuta üle
    }
    elseif ($sisu.GetType().Name -eq "Object[]") {
        $rida = "$nr.`t$aeg`t${param}:"
        Write-Output $rida $sisu
        $rida | Out-File -FilePath $fail -Append
        $sisu | Out-File -FilePath $fail -Append
    }
    else {
        $rida = "$nr.`t$aeg`t${param}:`t$sisu"
        Write-Output $rida
        $rida | Out-File -FilePath $fail -Append
    }
}

# Salvestame skripti käivitamise algusaja, et lõpus tööaega arvutada
$algus = Get-Date
Valjasta 0 "ALGUS" ("Aeg: " + (Get-Date -Format "dddd MM/dd/yyyy HH:mm K") + " Teostaja: Katriin Liivat")

# 1. MASINA NIMI, POWERSHELLI JA WINDOWSI VERSIOON
# PARANDUS: Kasutame Win32_OperatingSystem klassi (mitte dllhost protsessi), et saada Windowsi info
$os = Get-CimInstance Win32_OperatingSystem
Valjasta 1 "Hostname" (hostname)                                        # Käsk hostname tagastab arvuti võrgunime
Valjasta 1 "PS_versioon" $PSVersionTable.PSVersion.ToString()          # Süsteemimuutuja $PSVersionTable hoiab PowerShelli infot
Valjasta 1 "Windows_versioon" "$($os.Caption) (Versioon: $($os.Version), Build: $($os.BuildNumber))"

# 2. VÕRGUKONFIGURATSIOON
# Pärime võrgukaartide seaded -> filtreerime (Where-Object) ainult IP-ga kaardid -> valime (Select-Object) vajalikud veerud.
# @{Name="..."; Expression={...}} on nn arvutatud omadus, millega saab veerule anda oma nime ja vormindada sisu.
# -join ", " ühendab massiivi (nt IPv4 ja IPv6 aadressid) üheks komaga eraldatud tekstiks.
$vork = Get-CimInstance Win32_NetworkAdapterConfiguration | Where-Object { $_.IPEnabled -eq $true } | Select-Object `
    @{Name="Kirjeldus"; Expression={$_.Description}},
    @{Name="IP_aadress"; Expression={$_.IPAddress -join ", "}},
    @{Name="Vorgumask"; Expression={$_.IPSubnet -join ", "}},
    @{Name="Vaikeluus"; Expression={$_.DefaultIPGateway -join ", "}},
    @{Name="DHCP_lubatud"; Expression={$_.DHCPEnabled}},
    @{Name="MAC_aadress"; Expression={$_.MACAddress}}
Valjasta 2 "Vorgukonfiguratsioon" $vork

# 3. PROTSESSOR JA PÕHIMÄLU (RAM)
# (-join "; ") liidab protsessorite nimed kokku, kui masinas on mitu füüsilist protsessorit
$cpu = (Get-CimInstance Win32_Processor).Name -join "; "
# TotalPhysicalMemory tagastab mälu baitides; jagame 1GB-ga ja ümardame ([math]::Round) 2 komakohani
$ramGB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 2)
Valjasta 3 "Protsessor" $cpu
Valjasta 3 "RAM_kogus" "$ramGB GB"

# 4. GRAAFIKAKAART JA EKRAANI ERALDUSVÕIME
# Win32_VideoController sisaldab videokaardi ja aktiivse resolutsiooni andmeid
$gpu = Get-CimInstance Win32_VideoController | Select-Object `
    @{Name="Nimi"; Expression={$_.Name}},
    @{Name="Draiveri_versioon"; Expression={$_.DriverVersion}},
    @{Name="Draiveri_kuupaev"; Expression={if ($_.DriverDate) { $_.DriverDate.ToString("dd.MM.yyyy") } else { "Teadmata" }}},
    @{Name="Eraldusvoime"; Expression={"$($_.CurrentHorizontalResolution) x $($_.CurrentVerticalResolution)"}}
Valjasta 4 "Graafikakaart" $gpu

# 5. KÕVAKETTAD JA C:-KETTA VABA RUUM
# Get-Disk tagastab füüsilised kettad ja nende partitsioonitabeli tüübi (GPT või MBR)
$kettad = Get-Disk | Select-Object `
    @{Name="Ketas_nr"; Expression={$_.Number}},
    @{Name="Mudel"; Expression={$_.FriendlyName}},
    @{Name="Partitsioonitabel"; Expression={$_.PartitionStyle}},
    @{Name="Kogumaht_GB"; Expression={[math]::Round($_.Size / 1GB, 2)}}
Valjasta 5 "Kovakettad" $kettad

# Win32_LogicalDisk ja -Filter "DeviceID='C:'" küsib otse loogilise C:-ketta mahuandmeid
$cKetas = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$cVabaGB = [math]::Round($cKetas.FreeSpace / 1GB, 2)
$cKoguGB = [math]::Round($cKetas.Size / 1GB, 2)
Valjasta 5 "C_ketta_vaba_ruum" "$cVabaGB GB (kokku $cKoguGB GB)"

# 6. PCI-SIINI SEADMED
# Küsime kõik signeeritud draiverid ja filtreerime (-like "PCI\*") ainult need, mille seadme ID algab PCI-ga
$pci = Get-CimInstance Win32_PnPSignedDriver | Where-Object { $_.DeviceID -like "PCI\*" } | Select-Object `
    @{Name="Kirjeldus"; Expression={$_.Description}},
    @{Name="Tootja"; Expression={$_.Manufacturer}},
    @{Name="Versioon"; Expression={$_.DriverVersion}}
Valjasta 6 "PCI_seadmed" $pci

# 7. ARVUTI KASUTAJAD
# Get-LocalUser tagastab ainult lokaalsed kasutajakontod; (-not $_.Enabled) pöörab tõeväärtuse ümber (Disabled jaoks)
$kasutajad = Get-LocalUser | Select-Object `
    @{Name="Nimi"; Expression={$_.Name}},
    @{Name="Kirjeldus"; Expression={$_.Description}},
    @{Name="LocalAccount"; Expression={$true}},
    @{Name="Disabled"; Expression={-not $_.Enabled}}
Valjasta 7 "Kasutajad" $kasutajad

# 8. KÄIMASOLEVATE PROTSESSIDE ARV
# Sulud (Get-Process) koguvad kõik protsessid massiivi ja .Count loeb kokku nende koguarvu
$protsessideArv = (Get-Process).Count
Valjasta 8 "Protsesside_arv" $protsessideArv

# 9. 10 VIIMASENA KÄIVITATUD PROTSESSI
# Filtreerime välja süsteemiprotsessid, millel puudub StartTime -> sorteerime kahanevalt (-Descending) -> võtame esimesed 10 (-First 10)
$viimasedProtsessid = Get-Process | Where-Object { $null -ne $_.StartTime } | Sort-Object StartTime -Descending | Select-Object -First 10 `
    @{Name="Nimi"; Expression={$_.ProcessName}},
    @{Name="PID"; Expression={$_.Id}},
    @{Name="StartTime"; Expression={$_.StartTime.ToString("dd.MM.yyyy HH:mm:ss")}}
Valjasta 9 "10_viimast_protsessi" $viimasedProtsessid

# 10. KUUPÄEV JA KELLAAEG
# -Format "dd.MM.yyyy HH:mm:ss" vormindab aja kujule "päev.kuu.aasta tund:minut:sekund"
$kuupaev = Get-Date -Format "dd.MM.yyyy HH:mm:ss"
Valjasta 10 "Kuupaev_ja_kellaaeg" $kuupaev

# Arvutame New-TimeSpan käsuga algus- ja lõpuaja vahe millisekundites
$lopp = Get-Date
$ajakulu = [math]::Round((New-TimeSpan -Start $algus -End $lopp).TotalMilliseconds)
Valjasta "*" "TEHTUD" "$ajakulu ms`n`n"