# Design Document — Half Sword VR Mod

## 1. Cel projektu

Stworzyć działający tryb VR dla Half Sword (gra na UE5, brak natywnego wsparcia VR), z naciskiem na:

1. **Hand/head tracking** — ruch kontrolerów VR steruje fizyką ramion gracza (zamiast myszy), głowa steruje kamerą 1:1 z HMD.
2. **Item grabbing** — chwytanie przedmiotów.
3. **System obrażeń / utraty kontroli** — sensowne zachowanie VR przy knockout, uszkodzonych kończynach, stunie.

Zakres MVP (v1) jest świadomie ograniczony — patrz sekcja Decyzje projektowe.

---

## 2. Stack technologiczny

| Warstwa | Narzędzie | Rola |
|---|---|---|
| Render VR / stereo / head tracking | **UEVR** (praydog) | Wstrzykuje stereo rendering, 6DOF head tracking, podstawowy controller→input mapping. Działa zewnętrznie, nie modyfikuje plików gry. |
| Hooki do wnętrza gry / runtime introspection | **UE4SS** (RE-UE4SS) | Lua scripting, Live Property Viewer/Editor, dostęp do UObjects/UFunctions przez system refleksji UE. |
| Język modów | **Lua** | Główny język do pisania logiki (podobny do JS: tablice, funkcje, eventy, brak typów). |
| Silnik gry | **Unreal Engine 5.4** (Half Sword) | — |
| Headset | **Oculus Quest 2 jako PCVR** (Link/Air Link) | OpenXR. |

### Kluczowe API/dokumentacja
- UE4SS docs: `https://docs.ue4ss.com/`
- UEVR: `https://github.com/praydog/UEVR`, `uevr.io`
- UEVR Lua API: hooki na UFunctions, dostęp do UObjects, callbacki na engine tick / stereo rendering / input.
- Przykład gotowego moda (referencja struktury Lua): `https://github.com/massclown/HalfSwordTrainerMod`

---

## 3. Status instalacji (środowisko deweloperskie)

### Zrobione
- UE4SS zainstalowany w `...\Half Sword Demo\HalfSwordUE5\Binaries\Win64\` (pliki wgrane bezpośrednio do folderu z exe).
- Użyty **build UE4SS ze wsparciem dla UE 5.4** (zwykły/domyślny build nie pasował do wersji silnika gry — to było źródłem problemów na starcie).
- `UE4SS-settings.ini` → `GraphicsAPI = dx11` (wymagane, inaczej tekstury / GUI console renderują się czarno/źle).
- GUI Console (UE4SS Debugging Tools) działa poprawnie po zmianie powyższych dwóch rzeczy.
- Gra odpalana w **train room** (play mode) jako podstawowa plansza testowa — działa dobrze, nie jest wymagany `/game/Showcase`.

### Do zrobienia / sprawdzenia
- Otworzenie wewnątrz-gierkowej konsoli komend (klawisz `@` lub `F10` — domyślne keybindy `ConsoleEnablerMod`). Nie sprawdzone jeszcze czy działa.
- Live Property Viewer/Editor (zakładka w UE4SS GUI) — narzędzie do przeszukiwania/edycji właściwości obiektów w runtime. To główne narzędzie do Fazy 0 (eksploracja).

### Ważne ustawienia w `UE4SS-settings.ini` (`[Debug]`)
```ini
ConsoleEnabled = 1
GuiConsoleEnabled = 1
GuiConsoleVisible = 1
GraphicsAPI = dx11
```

### Pomijane na razie (nieobowiązkowe)
- **HalfSwordModInstaller** i **HalfSwordTrainerMod** — przydatne (spawn dummy/NPC, nieograniczone ragdollowanie, F4 = spawn training dummy), ale **niewymagane** do Fazy 0. Train room wystarcza jako plansza testowa. Można wrócić do tego później, jeśli potrzebny szybki spawn przeciwnika bez przechodzenia przez menu gry.

---

## 4. Kluczowe ustalenia techniczne (research)

- Half Sword wykorzystuje **pełną fizykę ragdoll bez hitboxów** — ostrza tną tam, gdzie mówi fizyka, nie z góry zdefiniowane hitboxy.
- Sterowanie myszą **nie odtwarza animacji** — **napędza fizyczny model ciała** (mysz → input do generatywnego/proceduralnego systemu animacji ramienia, zależnego od typu broni: dwuręczna/jednoręczna, ostra/obuchowa, krótka/długa).
- To oznacza: prawdopodobnie istnieje **jeden punkt wejścia** (coś w stylu `MouseDelta` → "wind-up direction"/swing target), do którego można podstawić dane z kontrolera VR i odziedziczyć całą resztę systemu animacji "za darmo".
- UEVR **nie ma** wbudowanej, dedykowanej logiki dla Half Sword — nie zna gry, nie wie jak zmapować kontroler na ten specyficzny system ragdoll-arm. UEVR daje tylko:
  - stereo rendering, head tracking,
  - surowe dane z kontrolerów (pozycja/rotacja/przyciski) w skrypcie Lua,
  - dostęp (przez Lua + system refleksji UE) do hookowania UFunctions i czytania/pisania właściwości obiektów gry.
  - **Reszta (łączenie kontrolera z systemem gry) to praca własna**, do zrobienia w Lua.
- Niewiadoma do zweryfikowania w Fazie 0: czy kluczowe zmienne/funkcje (`MouseDelta`, `IsUnconscious`, stan kończyn itd.) są **odsłonięte przez refleksję** (widoczne w UE4SS) — czy trzeba będzie kopać głębiej (memory pattern scanning, trudniejsze).

---

## 5. Decyzje projektowe (zakres MVP / v1)

### 5.1 Hands / head controls
- **Plan:** nie wyłączać fizyki playera, ale podpiąć silnik fizyczny pod ruch kontrolerów. Wyłączyć/zastąpić predefiniowane pozycje postawy zależne od ruchu myszy — ma zostać tylko czysta fizyka playera reagująca na pozycję kontrolerów.
- Mysz daje input 2D (X/Y delta), kontroler VR daje pełne 6DOF (pozycja 3D + rotacja) — trzeba zaprojektować rzutowanie 3D→2D (prawdopodobnie płaszczyzna względem kamery/tułowia gracza) + kalibrację czułości/martwych stref.
- System generowania pozy zależnej od broni (dwuręczna/jednoręczna/ostra/obuchowa) **zostaje nietknięty** — liczymy, że "dziedziczymy" go automatycznie, podstawiając tylko input na wejściu.

### 5.2 Item grabbing
- **Decyzja:** w v1 **zostaje oryginalny system** trigger zone + snap-to-socket (przedmiot łapany w predefiniowanym miejscu).
- Pełna kontrola nad chwytem (łapanie gdziekolwiek, np. za ostrze) — **odłożone na kolejny milestone**, nie w v1.
- Poczucie wagi przedmiotów — **zachowane automatycznie**, to osobny system fizyki niezależny od inputu, nie wymaga zmian.
- Do zrobienia: tylko remapping przycisku "chwyć" z myszy/klawisza na trigger kontrolera VR (prosty 1:1 input remap) + pozycja "ręki" w grze = pozycja kontrolera (dziedziczone z 5.1).

### 5.3 Obrażenia / utrata kontroli
Ogólna strategia: **tymczasowe odłączenie inputu z kontrolerów VR i przekazanie kontroli oryginalnej fizyce/animacji gry**, z różnymi wariantami per case:

- **Knockout (utrata przytomności):**
  - Stan binarny, scripted fall na ziemię.
  - Plan: po wykryciu stanu `unconscious` — całkowicie odłączyć input z kontrolerów (ręce/głowa), oddać kontrolę oryginalnemu ragdollowi.
  - Decyzja co do kamery podczas knockoutu: **start od fade-to-black / przejście do trzeciej osoby** (bezpieczniejsze dla komfortu VR), NIE przypinanie kamery do głowy ragdolla na starcie (ryzyko motion sickness przy niekontrolowanym ruchu kamery).
- **Połamane/powyrywane kończyny:**
  - Wymaga logiki **per-limb**, nie globalnego on/off.
  - Plan: każda kończyna ma własny stan `PlayerControlled` / `PhysicsControlled`. Gdy kończyna uszkodzona krytycznie → flaga `PhysicsControlled`, hook z 5.1 przestaje wysyłać dane pozycji dla tej kończyny, oddając ją fizyce gry.
  - Otwarte pytania do rozstrzygnięcia w trakcie pracy: czy dawać haptyczny feedback przy złamaniu, co z bronią w uszkodzonej ręce.
- **Tymczasowe utrudnienie sterowania (stun, lekkie obrażenia, niekrytyczne):**
  - **Nie przenosić 1:1** oryginalnego mechanizmu (np. drift/szum na ruchu ręki) — w VR powoduje silny dysonans proprioceptywny (gracz widzi, że prawdziwa ręka jest gdzie indziej niż wirtualna).
  - Plan: przenieść "utrudnienie" na inny kanał — np. tymczasowe zmniejszenie siły/szybkości reakcji broni w fizyce (broń "ciężka"/spowolniona) zamiast manipulacji pozycją ręki.
  - **Zasada ogólna z tego case'u:** wierne 1:1 przeniesienie mechaniki mouse-control na VR czasem jest błędem projektowym, nie tylko technicznym wyzwaniem — pamiętać o tym też przy innych mechanikach.
- Predefiniowane scripted reakcje na ból (np. łapanie się za twarz) — **nie przenosić do VR** (prawdziwy gracz fizycznie tego nie robi, powstanie dysonans między tym co robią ręce gracza a tym co robi awatar).

---

## 6. Plan fazowy

### Faza 0: Eksploracja (W TRAKCIE)
- [x] UE4SS (build UE5.4) zainstalowany i działający
- [x] Train room jako plansza testowa
- [ ] Otworzenie konsoli w grze (@ / F10)
- [ ] Live Property Viewer/Editor — eksploracja struktury obiektów
- [ ] Znalezienie punktu wejścia "mouse delta → swing target / pose"
- [ ] Znalezienie zmiennych stanu: IsUnconscious, limb health/damage state
- Cel: ustalić, czy kluczowe zmienne/funkcje są widoczne przez refleksję UE4SS, czy trzeba memory pattern scanning (trudniejsza ścieżka)

### Faza 1: Core motion control
- Instalacja i pierwszy test UEVR z Half Sword (Quest 2 przez Air Link/Link)
- Podstawienie pozycji kontrolera w miejsce inputu myszy (hook w Lua)
- Projekt rzutowania 3D (kontroler) → 2D (oryginalny input), kalibracja czułości
- Remapping przycisków (grab/trigger, half-sword grip, itd.)

### Faza 2: Knockout state
- Detekcja stanu unconscious (zmienna/event w grze)
- Odłączenie inputu z kontrolerów na czas knockoutu
- Implementacja fade-to-black / 3rd person podczas knockoutu

### Faza 3: Per-limb damage state
- Per-limb flag PlayerControlled / PhysicsControlled
- Test "feelu" martwej/niesprawnej ręki w VR

### Faza 4: Tymczasowe utrudnienia (stun, lekkie obrażenia)
- Eksperymenty z alternatywnym feedbackiem (haptyka, modyfikacja fizyki broni zamiast pozycji ręki)
- Najwięcej iteracji i testów "na sobie" (subiektywny VR comfort)

### Poza v1 (przyszłość)
Pełne, swobodne grabowanie przedmiotów (łapanie gdziekolwiek na obiekcie, nie tylko predefiniowany punkt uchwytu).

---

## 7. Środowisko / ścieżki referencyjne

- Instalacja gry: `...\Half Sword Demo\HalfSwordUE5\Binaries\Win64\`
- Plik ustawień UE4SS: `...\Win64\UE4SS-settings.ini`
- Log UE4SS: `...\Win64\ue4ss\UE4SS.log` (lub `...\Win64\UE4SS.log`, zależnie od wersji) — pierwsze miejsce do diagnostyki problemów.
- Struktura moda Lua (UE4SS):
  ```
  Mods/
    MójMod/
      scripts/
        main.lua
  ```
  + wpis/włączenie w `Mods/mods.txt`.
- Referencyjny `Types.lua` (definicje API UE4SS) — do podpięcia w VSCode dla autouzupełniania.

---

## 8. Otwarte pytania / ryzyka

- Czy `MouseDelta` i zmienne stanu obrażeń są odsłonięte przez refleksję UE (widoczne w UE4SS) — kluczowa niewiadoma blokująca/odblokowująca Fazę 1+. Do zweryfikowania w Fazie 0.
- Jak dokładnie zaprojektować rzutowanie 6DOF kontrolera na 2D input gry bez utraty "czytelności" zamachów przez system proceduralnej animacji.
- Subiektywny VR comfort przy knockout/stun — wymaga iteracyjnego testowania, nie da się w pełni zaprojektować z góry.
