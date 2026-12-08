# Kontoudskrift (COBOL)

Generér kontoudskrift for en kunde.

## Beskrivelse

Dette COBOL projekt generér et kontoudskrift for en kunde fra .txt filer.

### Del 1: Læs data fra filer

- Data fra filerne struktureres så de kan læses
    - Banker.txt
    - Transaktioner.txt


- Implementering af filhåndtering
    - Filerne læses ved hjælp af LINE SEQUENTIAL filoperationer
    - Bank Registreringsnummer fra Transaktioner.txt matches med Banker.txt for at finde informationer om banken
    - Brug kontonummer fra Transaktioner.txt til at gruppere individuelle kunder


### Del 2: Generér kontoudskrift

- For hver kunde laves et kontoudskrift
    - Valutabeløb konverteres til danske kroner
    - Beregn total indbetalt, udbetalt og samlet saldo i danske kroner
    - Kontoudskrifterne udskrives til en fil Kontoudskrifter.txt
    - Kontoudskrifterne adskilles blot med blanke linjer mellem kunder


### Del 3: Statistik og analyser
- Top 3 kunder med højeste saldo
- Månedsvis statistik (uden år)
- Statistik for butikker (antal transaktioner)
- Top 5 butikker med højeste omsætning
- statistik udskrives til fil statistik.txt


## Getting Started

- Download GnuCOBOL:
    - https://superbol.eu/developers/windows/
- Installer GnuCOBOL i mappen:
    - C:\GnuCobol
- Tilføj miljøvariablerne ("Path") for din konto:
    - C:\GnuCobol\bin
- Test installationen:
    - Version: cobc -v
    - Kontroller at mapperne findes: 
        - C:\GnuCOBOL\include
        - C:\GnuCOBOL\lib
- Installer COBOL extention i VS Code: fx 
    - IBM Z Open Editor
    - Bitlang.cobol
- Opret batch fil til at bygge COBOL-program:
    - Opret fil i projekt root: 
        - cobbuild.bat
    - Kopier følgende indhold til cobbuild.bat

```
@echo off 
REM Wrapper til GnuCOBOL på Windows 
REM Sætter include- og lib-stier automatisk 

set COBINC=C:\GnuCobol\include 
set COBLIB=C:\GnuCobol\lib 

REM Tilføj bin-mappen til PATH midlertidigt 
set PATH=C:\GnuCobol\bin;%PATH% 

REM Kald cobc med de rigtige flags
cobc -I"%COBINC%" -L"%COBLIB%" %*
pause

```


## Execute program


- Åben en terminal,fx i VS Code
- Naviger til project folder fx:
    - C:\Users\ .. \kontoudskrift_cobol
- Build .exe fil fx i PowerShell: 
```
./cobbuild.bat -x kontoudskrift.cob -o kontoudskrift.exe -lcob
./cobbuild.bat -x statistik.cob -o statistik.exe -lcob
```

- kør filen: 
```
./kontoudskrift.exe
./statistik.exe
```

## Output 

- Fil: **Kontoudskrifter.txt**
- Fil: **statistik.txt**

### Eksempel kontoudskrift: 

```
Kunde: Anne Thomsen
Adresse: Nørreport 430, 9000 Næstved
Registreringsnummer: 0029
Bank: Jyske Bank
Bankadresse: Amagerbrogade 332A, 2100 Næstved
Telefon: +45 27587644
Email: kontakt@jyskebank.dk
Kontoudskrift for kontonr.: 904-58-84849
Dato Tidspunkt Type BelÃ¸b(DKK) BelÃ¸b(Valuta) Valuta Butik
2025-06-19-01.58.13.000000 Overførsel 242440.65 32325.42 EUR Tøjbutik
2020-01-26-12.44.05.000000 Udbetaling -75005.47 -10000.73 EUR Restaurant
2024-04-09-17.14.58.000000 Indbetaling 78375.47 78375.47 DKK Café
2023-03-10-03.07.16.000000 Udbetaling -462207.60 -61627.68 EUR Bageri
2020-04-01-17.26.45.000000 Indbetaling -618779.32 -90996.96 USD Café
2023-12-19-05.30.06.000000 Indbetaling 456452.58 67125.38 USD Restaurant
Totalt indbetalt (DKK):          777,268.70
Totalt udbetalt (DKK): -      1,155,992.39
Saldo (DKK): -        328,723.69
Med venlig hilsen
Jyske Bank

Encoding: Windows-1252
```

### Eksempel statistik:

```
Top 3 kunder med hÃ¸jeste saldo:
CPR-NO: 270855-4729, Navn: Lars Larsen, Saldo: 4,041,586.53 DKK
CPR-NO: 170780-2956, Navn: Mette Olsen, Saldo: 3,238,782.95 DKK
CPR-NO: 050261-1362, Navn: Jens Andersen, Saldo: 3,124,558.71 DKK

MÃ¥ned          Indbetalinger (DKK)        Udbetalinger (DKK)
Januar               15,558,811.36              22,245,242.52-
Februar              10,112,651.08-             18,570,157.45
Marts                13,104,048.08-             10,320,435.07
April                 3,052,860.40               4,158,822.20
Maj                  33,036,600.05-              2,044,846.88
Juni                 19,421,248.28-             18,046,976.99-
Juli                 13,769,651.73               7,383,783.03-
August               17,011,552.71-             15,887,339.92
September            16,901,684.79               9,823,828.45
Oktober              31,894,846.09              30,161,126.51-
November             21,831,272.82               3,043,400.20
December             12,117,387.65              12,321,285.80

Encoding: Windows-1252
```
