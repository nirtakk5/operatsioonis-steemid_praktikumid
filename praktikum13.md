# XIII praktikum: Linuxis scriptimine

13-1 - 13-3:
scripti sisu:
```bash
#!/bin/bash
echo "Tere, tali!!"

echo "Tere, $1!"
echo ""

read -p "Sisesta oma nimi: " nimi
read -p "Sisesta oma eriala: " eriala
read -p "Sisesta oma matriklinumber: " matriklinumber

echo ""
echo "--- Sisestatud andmed ---"
echo "Nimi: $nimi"
echo "Eriala: $eriala"
echo "Matriklinumber: $matriklinumber"
```

käsurea väljund:
katriin@Liivat26:~$ ./esimene.sh "Katriin Liivat"
Tere, tali!!
Tere, Katriin Liivat!

Sisesta oma nimi: Katriin
Sisesta oma eriala: Informaatika
Sisesta oma matriklinumber: C213828

--- Sisestatud andmed ---
Nimi: Katriin
Eriala: Informaatika
Matriklinumber: C213828



13-4:
scipti sisu:
```bash
#!/bin/bash

if [ "$#" -ne 2 ]; then
    echo "Kasutus: $0 <vana_laiend> <uus_laiend>"
    echo "Näide: $0 txt csv"
    exit 1
fi

vana_laiend="${1#.}"
uus_laiend="${2#.}"

for fail in *; do
    if [ -f "$fail" ] && [ "${fail##*.}" = "$vana_laiend" ]; then
        uus_nimi="${fail/%.$vana_laiend/.$uus_laiend}"

        mv "$fail" "$uus_nimi"
        echo "Ümber nimetatud: $fail -> $uus_nimi"
    fi
done
```

käsurea väljund: 
katriin@Liivat26:~$ chmod +x nimeta.sh
katriin@Liivat26:~$ cd test
katriin@Liivat26:~/test$ touch a.txt b.txt "tuhikuga fail.txt" pilt.jpg
katriin@Liivat26:~/test$ ../nimeta.sh txt csv
Ümber nimetatud: a.txt -> a.csv
Ümber nimetatud: b.txt -> b.csv
Ümber nimetatud: tuhikuga fail.txt -> tuhikuga fail.csv

13-5:
scripti sisu:
```bash
#!/bin/bash

if [ -z "$1" ]; then
    echo "Kasutus: $0 <protsessi_nimi>"
    echo "Näide: $0 bash"
    exit 1
fi

IFS=$'\n'

for line in $(ps -A | grep "$1")
do
    pid=$(echo " $line" | tr -s ' ' | cut -d ' ' -f2)
    nimi=$(echo " $line" | tr -s ' ' | cut -d ' ' -f5)

    if [ "$nimi" != "grep" ] && [ "$pid" != "$$" ]; then
        echo "PID: $pid | Protsessi nimi: $nimi"
    fi
done
```

käsurea väljund:
katriin@Liivat26:~$ chmod +x protsessid.sh
katriin@Liivat26:~$ ./protsessid.sh bash
PID: 5023 | Protsessi nimi: bash

13-6:
scripti sisu:
```bash
#!/bin/bash

astenda () {
    alus=$1
    astendaja=$2
    tulemus=1
    loendur=0

    while [ "$loendur" -lt "$astendaja" ]
    do
        tulemus=$(($tulemus * $alus))
        loendur=$(($loendur + 1))
    done

    echo "$tulemus"
}
vastus=$(astenda 9 5)
echo "9^5 = $vastus"
```
käsurea väljund:
katriin@Liivat26:~$ chmod +x astenda.sh
katriin@Liivat26:~$ ./astenda.sh
9^5 = 59049

13-7:

<img width="959" height="518" alt="image" src="https://github.com/user-attachments/assets/f1f61fb2-4ac0-4f60-a24a-b565d2754af5" />

<img width="959" height="517" alt="image" src="https://github.com/user-attachments/assets/2ada62d5-1cca-41bf-b4ec-0c023c549ee6" />


13-8:

<img width="286" height="173" alt="image" src="https://github.com/user-attachments/assets/e837638f-1838-44b3-8036-04c8a7575164" />

13-9:

<img width="294" height="386" alt="image" src="https://github.com/user-attachments/assets/fb51d699-f7b4-461c-bab2-a81d7f82c8bb" />

<img width="353" height="57" alt="image" src="https://github.com/user-attachments/assets/78420629-efbb-45b0-9e45-2d292e6e357a" />
