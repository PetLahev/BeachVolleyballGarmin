# BeachVolleyball – instalace testovací verze na Garmin Forerunner 965

Díky, že pomáháš s testováním! Aplikace zatím není v obchodě Connect IQ, proto se do hodinek
nahrává ručně přes USB kabel. Zabere to asi 5 minut a nic se tím na hodinkách nerozbije –
aplikaci jde kdykoli zase smazat.

## Co budeš potřebovat

- Hodinky **Forerunner 965** a jejich **nabíjecí USB kabel**
- Počítač s **Windows** nebo **Mac**
- Soubor **`BeachVolleyball-fr965.prg`** – pošle ti ho autor aplikace
  (soubor je jen pro Forerunner 965, do jiných hodinek nepasuje)

Nic dalšího ze stránek Garminu stahovat ani instalovat nemusíš.
Na Macu budeš potřebovat jen jeden malý program, viz níže.

## Instalace

### 1. Připoj hodinky k počítači

Připoj hodinky kabelem k počítači a chvíli počkej, než se objeví.

- **Windows:** otevři *Průzkumník souborů → Tento počítač*. Hodinky uvidíš jako zařízení
  **Forerunner 965**.
- **Mac:** macOS tento typ zařízení sám neotevře. Stáhni a spusť zdarma program
  **OpenMTP** (<https://openmtp.ganeshrvel.com>); hodinky se v něm zobrazí.

### 2. Zkopíruj soubor do složky `GARMIN\Apps`

1. Otevři hodinky → **Internal Storage** (Interní úložiště) → **GARMIN** → **Apps**
   (může se jmenovat i **APPS**).
2. Zkopíruj do ní soubor **`BeachVolleyball-fr965.prg`**.
3. Počkej, až kopírování skončí.

> Složku `Apps` nepřejmenovávej ani nemaž, jsou v ní i ostatní aplikace z hodinek.

### 3. Odpoj hodinky

Ve Windows hodinky bezpečně odeber (nebo zavři OpenMTP na Macu) a odpoj kabel. Hodinky si
aplikaci načtou, chvíli to může trvat.

### 4. Najdi aplikaci v hodinkách

Na ciferníku stiskni **START** (pravé horní tlačítko). Otevře se seznam aktivit a aplikací –
**BeachVolleyball** bývá na jeho konci.
Pokud tam není, sjeď úplně dolů na **Přidat** a vyber ji mezi aplikacemi Connect IQ.

Aplikace mluví česky, pokud máš hodinky nastavené v češtině, jinak anglicky.

## Ovládání

| Tlačítko | Během zápasu |
|---|---|
| **UP** (levé prostřední) | bod pro tým A |
| **DOWN** (levé dolní) | bod pro tým B |
| **BACK** (pravé dolní) | vrátit poslední bod |
| **START** (pravé horní) | statistiky (čas, skóre setů, vzdálenost, kalorie, tep) |
| **Podržet UP** | menu zápasu (změna podání, ukončení zápasu) |

- Když tým vyhraje set, objeví se oznámení: **START** = potvrdit, **BACK** = omyl, vrátit bod.
- Na konci zápasu se ukáže souhrn: **START** = uložit aktivitu,
  **BACK** = vrátit se do zápasu (třeba když byl poslední bod omylem).
- Dotykový displej je během zápasu vypnutý, aby ho nepřepnul pot nebo písek.

Uložená aktivita se normálně synchronizuje do Garmin Connect (čas, tep, kalorie, GPS).
**Skóre a výsledky setů se v Garmin Connect u testovací verze nezobrazí** – to je
v pořádku. Garmin je ukazuje jen u aplikací nainstalovaných z obchodu.

## Když něco nefunguje

- **Aplikace spadne** (na hodinkách se objeví ikona s „IQ!“): připoj hodinky k počítači,
  otevři **GARMIN → Apps → LOGS** a pošli autorovi soubor **`CIQ_LOG.YML`**
  (na některých hodinkách `CIQ_LOG.TXT`). Napiš k tomu, co jsi zrovna dělal(a).
- **Aplikace se nezobrazuje:** zkontroluj, že soubor leží přímo ve složce `GARMIN\Apps`
  (ne v podsložce) a že má koncovku `.prg`. Pak hodinky odpoj a případně restartuj.
- Cokoli dalšího (špatně čitelné na slunci, nelogické ovládání, chyba ve skóre…):
  napiš autorovi, ideálně s fotkou displeje.

## Nová verze a odinstalace

- **Nová verze:** nový soubor `BeachVolleyball-fr965.prg` zkopíruj do `GARMIN\Apps`
  a starý přepiš.
- **Odinstalace:** smaž soubor `BeachVolleyball-fr965.prg` ze složky `GARMIN\Apps`.
  Uložené aktivity v hodinkách i v Garmin Connect zůstanou.
