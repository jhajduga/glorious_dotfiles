# README — Pełna instrukcja obsługi Twojego `.zshrc` (2025)

**Stack:** Oh-My-Zsh • powerlevel10k • fzf-tab • fzf keybindings • zsh-autosuggestions • zsh-syntax-highlighting • eza/ls • fd/find • bat/file • trash-cli • zoxide • mamba/conda hook • git QoL • helpers (ff/cdf/fcat/extract/gcof/gstashf/fkill/bak/dua/ports/myip/weather) • **packdir+** • **rm→trash-put**.

---

## 0) Wymagane pakiety i pluginy

### Pakiety (zainstaluj najpierw)

* **Podstawa:** `zsh`, `git`, `curl`
* **FZF & spółka:** `fzf`, `fd` (Debian/Ubuntu: `fd-find`), `bat` (Debian: `batcat`)
* **Listowanie:** `eza` (opcjonalnie; inaczej `ls`)
* **Kosz:** `trash-cli`
* **Nawigacja:** `zoxide`
* **Archiwa:** `unzip`, `p7zip-full`, `unrar` (opcjonalnie)
* **Conda/Mamba:** `mambaforge`/`miniforge`/`conda` (zalecana **mamba 2.0+**)

**Arch/EndeavourOS**

```bash
sudo pacman -S zsh git fzf fd bat eza trash-cli zoxide unzip p7zip unrar
```

**Debian/Ubuntu**

```bash
sudo apt update
sudo apt install zsh git fzf fd-find bat eza trash-cli zoxide unzip p7zip-full unrar
# zgodności nazw (jeśli trzeba):
echo 'alias fd=fdfind'  >> ~/.zshrc
echo 'alias bat=batcat' >> ~/.zshrc
```

### Oh-My-Zsh + pluginy

* **Oh-My-Zsh:**

  ```bash
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  ```
* **fzf-tab:**

  ```bash
  git clone https://github.com/Aloxaf/fzf-tab \
    "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fzf-tab"
  ```
* **zsh-syntax-highlighting:**

  ```bash
  git clone https://github.com/zsh-users/zsh-syntax-highlighting \
    "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
  ```

**W `.zshrc`:**

```zsh
plugins=(git sudo history zsh-autosuggestions fzf-tab zsh-syntax-highlighting)
```

---

## 1) Szybki start

* **TAB** – autouzupełnianie przez **fzf-tab** z **podglądem** (katalogi: `ls`; pliki: `bat`; git: log/diff; systemd: status; kill/ps: cmd procesu; env: wartość).
* **Ctrl-R** – historia (FZF), **Ctrl-T** – pliki, **Alt-C** – fuzzy `cd`.
* **Zoxide:** `z foo bar` skacze po fragmentach ścieżek, `zi` tryb interaktywny.
* **Kosz:** `rmlistf`, `rmrestoref`, `rmemptyf 30` (starsze niż 30 dni).
* **Git QoL:** `gs`, `gc "msg"`, `gcof` (branch picker), `gstashf`.
* **Pakowanie:** **`packdir` (packdir+)** – patrz sekcja 4.6.
* **Kasowanie:** **`rm` przenosi do kosza** (trash-put) — patrz sekcja 4.7.
* **Env:** `g4env` aktywuje `g4rt_devel` (mamba/conda hook).

> **Nie zapomnij**: używaj **TAB** (fzf-tab) wszędzie gdzie się da; **SIGTERM (15)** w `fkill` jest domyślny; `realrm` zawsze dostępne, gdybyś jednak potrzebował prawdziwego rm.

---

## 2) Skróty klawiszowe

**Globalne (FZF):**

* `Ctrl-R` — historia
* `Ctrl-T` — plik
* `Alt-C` — cd (katalogi)

**W oknie FZF (w tym fzf-tab po TAB):**

* `Ctrl-A` – zaznacz wszystko
* `Ctrl-D` – odznacz wszystko
* `Ctrl-Space` – przełącz zaznaczenie
* `Alt-P` – pokaż/ukryj podgląd

**Tryb edycji:** emacs (`bindkey -e`) — **bez vi-mode**.
**Ukryte pliki w completion:** `setopt GLOB_DOTS` (TAB widzi `.env`, `.gitignore`, …).

---

## 3) Autouzupełnianie z podglądem — fzf-tab

Działa po **TAB**:

* **Katalog** → `ls -lah` (katalogi na górze),
* **Plik** → `bat` (kolory/numery; fallback `file --mime`),
* **`cd`** → podgląd zawartości,
* **`git checkout`** → ostatnie commity gałęzi,
* **`git add`** → `git diff`/`bat`,
* **`kill`/`ps`** → `cmd` procesu po PID,
* **`systemctl`** → `status` (120 linii),
* **`export`/`unset`** → wartość zmiennej,
* **`tldr`** (jeśli masz) → skrócone manuale.

---

## 4) Aliasy i funkcje — opis i przykłady

### 4.1. Listowanie / nawigacja

* `ls`, `ll`, `la` — jeśli masz **eza**: kolor, ikony, git; inaczej kolorowy `ls`.
* `lt`, `lta` — drzewko katalogu (2 poziomy / pełne).
* `cdf` — fuzzy `cd` (podgląd w `ls`).
* `z <frazy>`, `zi` — zoxide (alias `cd='z'`, więc klasyczne `cd` też działa „sprytnie”).

**Przykłady:**

```bash
cdf
z proj api
zi
lt
```

### 4.2. Pliki i wyszukiwanie

* `ff` — wybierz plik (FZF) i otwórz w `code` lub `$EDITOR`.
* `fcat [DIR]` — wybierz plik i podejrzyj w `bat`.
* `extract <plik>` — rozpakuj `.tar.gz/.xz/.bz2/.zst/.zip/.7z/.rar` itd.
* **`packdir` (packdir+)** — rozbudowane pakowanie (patrz 4.6).

**Przykłady:**

```bash
ff
fcat src
extract backup.tar.zst
```

### 4.3. Git (QoL)

* `gs` (`git status -sb`)
* `gc "msg"` — commit
* `gk` — checkout
* `pull`, `push` (push robi też `--tags`)
* `gb`, `stash`
* `gcof` — wybór gałęzi (log preview)
* `gstashf` — wybór stasha (diff preview) + `apply`

### 4.4. Historia / procesy / utility

* `h` — historia przez FZF
* `fkill [SIG]` — wybierz proces(y) i zabij (**domyślnie SIGTERM 15**, np. `fkill 9` dla SIGKILL)
* `dua [dir]` — rozmiary katalogów (sort)
* `ports` — kto nasłuchuje
* `myip` — publiczne IP
* `weather` — pogoda (Kraków; zmień w aliasie, jeśli chcesz)

### 4.5. Kosz (trash-cli)

* `rmlistf` — przegląd kosza (FZF + podgląd)
* `rmrestoref` — przywracanie wybranych wpisów
* `rmemptyf 30` — opróżnianie kosza ze wszystkiego **starszego niż 30 dni** (pyta o potwierdzenie)

### 4.6. **packdir+ — rozbudowane pakowanie**

**Co potrafi:**

* **Kompresja:** `-z` (gzip, **domyślnie**; użyje `pigz`, jeśli dostępny), `-j` (bzip2), `-J` (xz), `-Z` (zstd).
* **Wykluczanie:** wiele `-e 'pattern'` (np. `-e '.git' -e 'node_modules'`).
* **Nazwanie paczki i katalog wyjściowy:** `-n <nazwa>`, `-o <outdir>`.
* **Wiele celów** na raz (każdy do osobnego archiwum).
* Działa dla **katalogów** i **pojedynczych plików**.

**Przykłady:**

```bash
packdir                          # bieżący katalog → ./<cwd>.tar.gz
packdir foo bar                  # foo.tar.gz i bar.tar.gz
packdir -o out -n build-2025 src/# out/build-2025.tar.gz
packdir -Z proj/                 # proj.tar.zst (zstd -19 -T0)
packdir -J -e '.git' -e 'node_modules' app/
```

**Tipy:**

* `-Z` (zstd) jest szybkie i skuteczne (CPU-intensywne, ale wielowątkowe).
* Gdy masz `pigz`, domyślne gzip (`-z`) jest **wielowątkowe**.

### 4.7. **`rm` → trash-put (bezpieczne usuwanie)**

* `rm` **nie kasuje trwale** — przenosi do kosza przez **`trash-put`**.
* Wspiera typowe flagi: `-r/-R/-d`, `-f`, `-i`, `--` (koniec opcji).
* **Bezpieczniki:** odmawia dla krytycznych ścieżek (`/`, `/etc`, `/usr`, …).
* `-i` — prosi o potwierdzenie (chyba że podasz `-f`).
* **Prawdziwe rm** zawsze dostępne jako **`realrm`**.

**Przykłady:**

```bash
rm plik.txt              # do kosza
rm -r folder             # katalog → kosz
rm -i ważne.pdf          # zapyta o potwierdzenie
realrm -rf tmp-test      # faktyczne usunięcie (ostrożnie!)
rmlistf                  # zobacz co jest w koszu
rmrestoref               # wybierz i przywróć
rmemptyf 30              # usuń z kosza >30 dni (trwale)
```

> **Nie zapomnij:** zanim sięgniesz po `realrm`, sprawdź `rmlistf`/`rmrestoref`.
> `rmemptyf` **usuwa trwale** (jak `trash-empty`), ale tylko te **starsze niż N dni**.

---

## 5) Conda/Mamba

* Autowykrycie prefixu (`$HOME/mambaforge`/`miniforge3`/…).
* **Mamba 2.0+**: używany nowy hook (`mamba shell hook`), **nie** ładujemy `mamba.sh`.
* Fallback do hooka **Condy**.

**Twoje środowisko:**

```bash
g4env   # aktywuje g4rt_devel (mamba/conda)
```

---

## 6) Najlepsze praktyki („nie zapomnij używać…”)

* **TAB (fzf-tab)** — ścieżki, gałęzie, usługi, zmienne — **zawsze** szybciej i bez literówek.
* **Ctrl-R** — znajdziesz stare polecenia w sekundę.
* **`z`/`zi`/`cdf`** — nawigacja bez bólu.
* **`gcof`/`gstashf`** — mniej pomyłek w Gicie (podgląd log/diff).
* **`packdir`** — `-Z` dla szybkości, `-e` dla wykluczeń, `-o/-n` dla porządku.
* **`rm`** — bezpiecznie; **`realrm`** tylko świadomie.
* **`fkill`** — najpierw **SIGTERM 15** (domyślnie), **SIGKILL 9** tylko gdy trzeba.

---

## 7) Debug / utrzymanie

**Sprawdź pluginy i style:**

```bash
test -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fzf-tab" || echo "Brakuje fzf-tab"
test -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" || echo "Brakuje zsh-syntax-highlighting"
zstyle -L | grep fzf-tab
```

**Debian/Ubuntu zgodności:**

```bash
which fdfind >/dev/null || sudo apt install fd-find
which batcat  >/dev/null || sudo apt install bat
```

**Mamba ostrzega o `mamba.sh`?**

```bash
export CONDA_HOME="${CONDA_HOME:-$HOME/miniforge3}"
mamba shell init -s zsh -p "$CONDA_HOME"
exec zsh
```

**Aktualizacje:**

```bash
omz update
(cd "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fzf-tab" && git pull)
# fzf (jeśli instalowany skryptem):
~/.fzf/install --all
```

**Backup:**

```bash
mkdir -p ~/.glorious_dosfiles/backup
cp -v ~/.zshrc ~/.p10k.zsh ~/.glorious_dosfiles/backup/
```

---

## 8) Mini-ściąga

* **FZF:** `Ctrl-R` (historia) • `Ctrl-T` (plik) • `Alt-C` (cd)
* **TAB:** autouzupełnianie z podglądem (fzf-tab; ukryte pliki włączone)
* **Nawigacja:** `z`, `zi`, `cdf`
* **Pliki:** `ff`, `fcat`, `extract`, **`packdir`** (`-Z/-J/-j/-z`, `-e`, `-o`, `-n`)
* **Git:** `gs`, `gc`, `gcof`, `gstashf`
* **Procesy:** `h`, `fkill` (**SIGTERM 15** domyślnie)
* **Kosz:** `rm`→kosz, `realrm` (ostrożnie), `rmlistf`, `rmrestoref`, `rmemptyf 30`
* **Env:** `g4env` (aktywuj `g4rt_devel`)

