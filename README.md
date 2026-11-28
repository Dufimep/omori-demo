# OMORI-like Demo (Godot 4)

Repo: **https://github.com/Dufimep/omori-demo**

Prototype game kecil bergaya **OMORI**: eksplorasi top-down, karakter beranimasi 4 arah, dual world (Headspace vs dunia nyata), dialog, dan battle turn-based dengan **sistem emotion**.

Dibuat dengan **Godot 4.3**. Dunia dirender di **320×240** lalu di-scale 3× (piksel tajam, nearest filter), sedangkan UI dirender di **960×720** supaya teks tetap bersih dan mudah dibaca.

## Cara Menjalankan

1. Install **Godot 4.3+** (standard, bukan .NET): https://godotengine.org/download
2. Buka Godot → **Import** → pilih folder `omori-demo/` → pilih `project.godot`.
3. Tekan **F5** (Run Project).

Atau lewat terminal (kalau `godot` ada di PATH):

```bash
cd omori-demo
godot --path .
```

## Main di HP (Android)

- **Download cepat dari HP**: buka **https://github.com/Dufimep/omori-demo/releases/latest** → unduh `omori-demo.apk` (~30 MB) → buka → izinkan *Install unknown apps* → install.
- **APK lokal**: `build/android/omori-demo.apk` (tidak ikut ke repo karena ada di `.gitignore`).
- **Auto-build**: workflow `.github/workflows/android-apk.yml` build APK tiap push ke `main`. Buka tab **Actions** → run terbaru → unduh artifact **omori-demo-apk** (`.zip`, extract dulu di HP).
- APK ini untuk **arm64-v8a** (kebanyakan HP Android modern). Buka game dalam posisi **landscape**.
- Tombol sentuh (D-pad, `E`, `⇄`) muncul di layar; tombol battle sudah bisa langsung diketuk.
- Ini **debug APK** (pakai debug keystore). Kalau mau upload ke Play Store, ganti ke release keystore milikmu sendiri.

## Kontrol

| Aksi | Tombol |
|------|--------|
| Gerak | **WASD** / **Panah** |
| Interaksi / lanjut dialog | **E** / **Space** / **Enter** |
| Ganti dunia (cepat) | **Tab** / **Q** |
| Battle | Klik/ketuk tombol aksi |
| HP (sentuh) | D-pad di kiri bawah, `E` & `⇄` di kanan bawah |

## Fitur Demo

- **Semua benda bisa di-interact**: kasur, meja/komputer, rak buku, tanaman, karpet, jendela, kardus, lemari, pintu, dan NPC. Prompt **E · Nama** muncul di atas kepala saat kamu dekat.
- **Karakter utama custom** (dibuat dengan PixelLab): 4 arah, animasi jalan 6 frame per arah, idle, shadow, footstep SFX, ukuran diperbesar (4 screen px per source px, tetap pixel-perfect).
- **Dual world**: Headspace (hangat) ⇄ dunia nyata (gelap, dingin). Transisi fade + musik berbeda.
- **Map/room custom** (dibuat dengan PixelLab, dirapikan manual): kamar Headspace yang hangat dan kamar dunia nyata yang gelap, lengkap dengan pintu, jendela, kasur, meja, rak buku, tanaman, dan karpet. shading diratakan + properti kecil ditaruh manual (poster, jam, cangkir, buku, sandal, boneka, foto, hoodie) supaya tidak terkesan "terlalu AI".
- **UI dari PixelLab**: panel dialog dan panel battle (background putih di-key jadi transparan), teks tetap memakai font bawaan Godot yang bersih.
- **Dialog**: kotak dialog dengan nama pembicara + efek typewriter.
- **Battle turn-based**:
  - **Sistem emotion**: Senang > Marah > Sedih > Senang (advantage 1.5×, disadvantage 0.6×).
  - Aksi: Serang, ubah emosi (Senang/Sedih/Marah), Pulihkan (pakai Juice), Kabur.
  - Enemy AI bisa ganti emosi untuk meng-counter kamu.
  - Menang / kalah / kabur punya alur berbeda.
- **Audio**: 3 lagu (Headspace, dunia nyata, battle) + SFX langkah, serang, heal, emosi, pintu, menang, kalah, UI.
- **Pixel-perfect world**: base 320×240, integer scale 3×, nearest filter. UI 960×720 dengan font halus.

## Struktur Project

```
omori-demo/
├── project.godot
├── scenes/Main.tscn
├── scripts/
│   ├── game.gd        # world manager, dual world, collision, interaksi
│   ├── player.gd      # gerak + animasi 4 arah (spritesheet Sunny)
│   ├── npc.gd         # NPC + dialog
│   ├── dialogue.gd    # kotak dialog typewriter
│   ├── battle.gd      # battle turn-based + emotion
│   ├── pixel_bar.gd   # bar HP/Juice custom
│   └── audio.gd       # autoload musik + SFX
├── assets/
│   ├── characters/    # sunny.png, sesuatu.png (PixelLab), ninja/samurai (CC0)
│   ├── rooms/         # room final (headspace + real)
│   │   └── source/    # room mentah hasil PixelLab (untuk regenerasi)
│   ├── ui/            # panel dialog & battle (PixelLab)
│   ├── audio/music/   # lagu CC0
│   ├── audio/sfx/     # SFX CC0 (Kenney) + chime prosedural
│   └── fonts/         # font pixel (opsional)
├── tools/
│   ├── build_assets.py    # generator room/SFX lama (fallback)
│   ├── build_character.py # rakit spritesheet karakter PixelLab
│   ├── dress_rooms.py     # ratakan shading + taruh prop pixel manual
│   └── pixellab_gen.py    # helper REST API PixelLab
└── tests/             # scene uji (battle, interaksi, screenshot)
```

## Kredit & Lisensi Aset

- **Karakter utama `sunny.png`, enemy `sesuatu.png`, panel UI `dialog_panel.png` / `battle_panel.png`, dan room dasar `assets/rooms/source/*_raw.png`**: dibuat dengan **[PixelLab](https://www.pixellab.ai/)** (AI pixel art) khusus untuk demo ini.
- **Properti kecil di room** (poster, jam, cangkir, buku, sandal, boneka, foto, hoodie, dll.): digambar manual lewat `tools/dress_rooms.py` — bebas dipakai.
- **Sprite NPC (ninja/samurai), tileset, font, dan sebagian musik**: [Ninja Adventure Asset Pack](https://pixel-boy.itch.io/ninja-adventure-asset-pack) oleh **Pixel-boy & AAA** — lisensi **CC0 1.0**.
- **SFX** (footstep, slash, door, UI click, jingle menang/kalah): **[Kenney](https://kenney.nl/)** — *RPG Audio*, *UI Audio*, *Music Jingles* — lisensi **CC0 1.0**.
- **SFX chime heal/emotion**: disintesis sendiri secara prosedural (`tools/build_assets.py`) — bebas dipakai.
- **Kode**: bebas kamu pakai/modifikasi.

> Catatan: ini **demo/prototype**, bukan game komersial. Nama "OMORI" hanya referensi gaya; tidak ada aset OMORI asli di sini.

## Regenerasi Aset (opsional)

Token PixelLab disimpan di `~/.pixellab_token` (jangan di-commit).

```bash
# karakter 4 arah + animasi jalan (1 generasi per arah)
python3 tools/pixellab_gen.py character
python3 tools/pixellab_gen.py walk <character_id> south
python3 tools/pixellab_gen.py walk <character_id> east <animation_group_id>
# room / UI / enemy
python3 tools/pixellab_gen.py room headspace2 "<prompt>" 778001
python3 tools/pixellab_gen.py ui dialog "<prompt>" 512 160
python3 tools/pixellab_gen.py sprite sesuatu "<prompt>"
# rakit spritesheet Godot
python3 tools/build_character.py
python3 tools/dress_rooms.py   # raw room -> final room (props + palet)
```

> Akun trial PixelLab membatasi **1 generasi paralel** dan jumlah generasi terbatas (generate UI panel menghabiskan **15 generasi** per panel). Cek saldo dengan `python3 tools/pixellab_gen.py balance`.
