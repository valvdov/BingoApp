# Bingo Controller

## English (UK)

Bingo Controller is a native SwiftUI application for running a live bingo-style show on macOS and iPadOS. It is designed for event control: a numbered board, full-screen media playback, a customisable visual style, a BINGO overlay with audio, persistent settings, and exportable selection history.

## Supported Platforms

- macOS
- iPadOS

The macOS build keeps the optimised AppKit-backed video rendering path. The iPadOS build uses UIKit-backed video rendering and SwiftUI file import/export APIs.

## Main Features

- 10-column bingo number grid.
- Configurable total number count.
- Tap a number to mark it and open its matching video.
- Undo the last selected number.
- Reset the board with confirmation.
- Rules video button.
- Export selection history as `bingo_history.txt`.
- Full-screen video overlay with play/pause, scrubbing, and auto-hiding controls.
- Background video loop behind the board.
- BINGO overlay toggled with the `B` key on macOS.
- Custom BINGO audio file that loops while the BINGO overlay is visible.
- Persistent settings using `@AppStorage` and security-scoped bookmarks where needed.
- Customisable cell style: opacity, cell colour, number colour, font size, marked cell colour, cross colour, and cross size.

## Project Structure

```text
BingoController/
├── BingoControllerApp.swift      # App entry point and platform-specific scene setup
├── ContentView.swift             # Root layout: background, header, grid, controls, overlays
├── GameViewModel.swift           # Game state, persistence, media paths, audio/video control
├── BackgroundVideoView.swift     # Platform-specific AVPlayerLayer background video
├── VideoOverlayView.swift        # Full-screen video player with controls and scrubbing
├── BingoGridView.swift           # Number grid and cell rendering
├── BingoOverlayView.swift        # BINGO overlay
├── HeaderView.swift              # Top bar with title, count, and settings button
├── BottomControlsView.swift      # Undo, rules, export, and reset controls
├── SettingsView.swift            # Settings sheet and media pickers
└── Assets.xcassets               # App icons and visual assets
```

## Media Setup

Open settings with the gear button and choose the media files/folders.

### Number Videos

Choose a folder containing videos named by number:

```text
1.mov
2.mov
3.mov
...
74.mov
```

When number `27` is selected, the app looks for:

```text
27.mov
```

### Background Video

Choose one video file to loop silently behind the board.

### Rules Video

Choose one video file for the `Правила` / Rules button.

### BINGO Song

Choose an audio file for the BINGO overlay. The song starts when BINGO is shown and stops when BINGO is hidden.

## Controls

| Action | Result |
|---|---|
| Tap/click a number | Mark the number and open its video |
| Double tap/click a number | Unmark the number |
| Long press a number | Unmark the number |
| `Отмена` / Undo | Remove the last marked number |
| `Правила` / Rules | Open the rules video |
| `Скачать` / Download | Export selection history |
| `Сброс` / Reset | Clear the board after confirmation |
| `B` on macOS | Show/hide the BINGO overlay and audio |
| Space in video overlay | Play/pause the video |
| Tap/click video overlay | Play/pause and show controls briefly |
| Escape on macOS | Close the video overlay |

## Video Overlay Behaviour

Videos open paused. The close button and progress bar appear briefly, then hide so they do not distract from playback. Tap/click the video to show the controls again and toggle play/pause. The progress bar supports scrubbing.

## Settings

The settings screen includes:

- total number count;
- normal cell opacity;
- normal cell colour;
- number text colour;
- number font size;
- marked cell colour;
- cross colour;
- cross size;
- number video folder;
- background video;
- rules video;
- BINGO song.

Settings are saved automatically. On sandboxed macOS builds, selected files and folders are stored with security-scoped bookmarks so access can be restored after relaunch. If files are moved or the app is installed on another machine, select them again in settings.

## Running in Xcode

1. Open `BingoController.xcodeproj` in Xcode.
2. Select the `BingoController` scheme.
3. Choose a destination:
   - `My Mac` for macOS;
   - a connected iPad or iPad simulator for iPadOS.
4. Press `Run`.
5. Open settings and choose the required media files/folders.

## Building a macOS `.app`

For a distributable macOS app:

1. In Xcode, choose `Product` -> `Archive`.
2. Open `Window` -> `Organizer`.
3. Select the archive.
4. Click `Distribute App`.
5. Choose `Copy App` for local testing, or the appropriate signing option for distribution.

Archives are stored by Xcode under:

```text
~/Library/Developer/Xcode/Archives/
```

Use Organizer to export the final `.app` cleanly.

## iPadOS Testing

For iPadOS, run from Xcode on a connected iPad, use TestFlight, or export an Ad Hoc build if your devices are registered in your Apple Developer account.

## Notes

- The app is intentionally dark-mode first.
- The UI avoids heavy effects where possible to keep playback and board interaction responsive.
- Background and overlay videos use `AVPlayerLayer` through platform-specific representables.
- The app uses native Apple frameworks only: SwiftUI, AVFoundation, AVKit, AppKit on macOS, and UIKit on iPadOS.

---

## Русский

Bingo Controller — нативное SwiftUI-приложение для управления live bingo-шоу на macOS и iPadOS. Оно сделано для работы на мероприятиях: сетка номеров, полноэкранное воспроизведение видео, настраиваемый внешний вид, BINGO-оверлей со звуком, сохранение настроек и экспорт истории выбранных номеров.

## Поддерживаемые платформы

- macOS
- iPadOS

На macOS используется оптимизированный AppKit-путь для отображения видео. На iPadOS используется UIKit-путь и системные SwiftUI API для выбора и экспорта файлов.

## Основной функционал

- Сетка номеров в 10 колонок.
- Настраиваемое общее количество номеров.
- Нажатие на номер отмечает его и открывает соответствующее видео.
- Отмена последнего выбранного номера.
- Сброс всей игры с подтверждением.
- Кнопка видео правил.
- Экспорт истории выбора в `bingo_history.txt`.
- Полноэкранный видеооверлей с паузой, воспроизведением, перемоткой и автоскрытием контролов.
- Зацикленное фоновое видео за сеткой.
- BINGO-оверлей по клавише `B` на macOS.
- Выбор собственной песни для BINGO: музыка играет, пока надпись BINGO на экране.
- Сохранение настроек через `@AppStorage` и security-scoped bookmarks там, где это нужно.
- Настройка ячеек: прозрачность, цвет ячеек, цвет цифр, размер шрифта, цвет отмеченных ячеек, цвет крестика и размер крестика.

## Структура проекта

```text
BingoController/
├── BingoControllerApp.swift      # Точка входа и platform-specific настройка сцены
├── ContentView.swift             # Корневой layout: фон, header, сетка, controls, overlays
├── GameViewModel.swift           # Состояние игры, сохранение, пути к медиа, audio/video logic
├── BackgroundVideoView.swift     # Фоновое видео через AVPlayerLayer
├── VideoOverlayView.swift        # Полноэкранный видеооверлей с контролами и перемоткой
├── BingoGridView.swift           # Сетка номеров и отрисовка ячеек
├── BingoOverlayView.swift        # BINGO-оверлей
├── HeaderView.swift              # Верхняя панель: счётчик, заголовок, настройки
├── BottomControlsView.swift      # Отмена, правила, скачать, сброс
├── SettingsView.swift            # Настройки и выбор файлов
└── Assets.xcassets               # Иконки и ассеты
```

## Подготовка медиа

Открой настройки через кнопку с шестерёнкой и выбери нужные файлы/папки.

### Видео номеров

Выбери папку, где видео названы по номерам:

```text
1.mov
2.mov
3.mov
...
74.mov
```

Если выбран номер `27`, приложение ищет файл:

```text
27.mov
```

### Фоновое видео

Выбери один видеофайл, который будет зацикленно играть без звука за сеткой.

### Видео правил

Выбери один видеофайл для кнопки `Правила`.

### Песня BINGO

Выбери аудиофайл для BINGO-оверлея. Песня запускается при показе BINGO и останавливается, когда BINGO скрывается.

## Управление

| Действие | Результат |
|---|---|
| Нажать на номер | Отметить номер и открыть его видео |
| Двойное нажатие на номер | Снять отметку |
| Долгое нажатие на номер | Снять отметку |
| `Отмена` | Убрать последний отмеченный номер |
| `Правила` | Открыть видео правил |
| `Скачать` | Экспортировать историю выбора |
| `Сброс` | Очистить игру после подтверждения |
| `B` на macOS | Показать/скрыть BINGO и музыку |
| Space в видеооверлее | Пауза/воспроизведение |
| Нажатие по видео | Пауза/воспроизведение и краткий показ контролов |
| Escape на macOS | Закрыть видеооверлей |

## Поведение видеооверлея

Видео открывается на паузе. Крестик закрытия и прогресс-бар появляются ненадолго, затем скрываются, чтобы не отвлекать от просмотра. Нажатие по видео снова показывает контролы и переключает паузу/воспроизведение. Прогресс-бар можно перетаскивать для перемотки.

## Настройки

В настройках доступны:

- общее количество номеров;
- прозрачность обычных ячеек;
- цвет обычных ячеек;
- цвет цифр;
- размер цифр;
- цвет отмеченной ячейки;
- цвет крестика;
- размер крестика;
- папка видео номеров;
- фоновое видео;
- видео правил;
- песня BINGO.

Настройки сохраняются автоматически. В sandbox-сборках macOS выбранные файлы и папки сохраняются через security-scoped bookmarks, чтобы доступ можно было восстановить после перезапуска. Если файлы были перенесены или приложение запущено на другом устройстве, выбери их заново в настройках.

## Запуск в Xcode

1. Открой `BingoController.xcodeproj` в Xcode.
2. Выбери схему `BingoController`.
3. Выбери устройство:
   - `My Mac` для macOS;
   - подключённый iPad или iPad Simulator для iPadOS.
4. Нажми `Run`.
5. Открой настройки и выбери нужные видео/папки/аудио.

## Сборка macOS `.app`

Чтобы получить готовое macOS-приложение:

1. В Xcode выбери `Product` -> `Archive`.
2. Открой `Window` -> `Organizer`.
3. Выбери созданный архив.
4. Нажми `Distribute App`.
5. Выбери `Copy App` для локального теста или подходящий вариант подписи для распространения.

Архивы Xcode физически лежат здесь:

```text
~/Library/Developer/Xcode/Archives/
```

Но доставать готовый `.app` лучше через Organizer.

## Тестирование на iPadOS

Для iPadOS можно запускать приложение из Xcode на подключённом iPad, использовать TestFlight или сделать Ad Hoc build, если устройства добавлены в Apple Developer account.

## Заметки

- Приложение рассчитано на тёмный интерфейс.
- Тяжёлые визуальные эффекты сведены к минимуму, чтобы сетка и видео работали отзывчиво.
- Фоновое и полноэкранное видео отображаются через `AVPlayerLayer` с platform-specific representable.
- Используются только нативные Apple frameworks: SwiftUI, AVFoundation, AVKit, AppKit на macOS и UIKit на iPadOS.
