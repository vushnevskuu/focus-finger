# FingerFocus

Минималистичное macOS-приложение для фокуса: вы выбираете **разрешённые Spaces** (рабочие столы Mission Control). Если переключиться на другой Space — показывается оверлей, звук, приложение возвращает вас обратно.

---

## Установка

**Требования:** macOS 14+, Xcode или Command Line Tools (Swift).

```bash
git clone https://github.com/vushnevskuu/focus-finger.git
cd focus-finger
chmod +x build.sh
./build.sh
open FingerFocus.app
```

Либо из папки репозитория после клона:

```bash
cd FingerFocus   # если клонировали весь монорепо — путь к каталогу с Package.swift
./build.sh
open FingerFocus.app
```

Сборка создаёт `FingerFocus.app` в текущей директории.

---

## Как пользоваться

1. **TARGET** — отметьте галочками Spaces, где вам **разрешено** находиться во время сессии (текущий отмечен точкой `•`).
2. **TIME** — выберите длительность пресетом или введите своё число минут в **CUSTOM**.
3. **Accessibility** — для работы мониторинга окон нужно разрешение «Универсальный доступ». Нажмите **Grant** в настройках системы или **Skip**, если осознанно обходите проверку.
4. Нажмите **START** — начнётся сессия; окно приложения скрывается, остаётся компактный HUD.
5. **Выход из сессии** — зажмите HUD **3 секунды** (индикатор на HUD).

После таймера — экран завершения, кнопка **CONFIRM** возвращает к настройке.

---

## Разрешения

| Разрешение | Зачем |
|------------|--------|
| **Accessibility** | Отслеживание активного приложения/окна и возврат фокуса |

Для полного поведения (определение окон) может понадобиться **Запись экрана** в настройках macOS — приложение проверяет статус, но старт сессии привязан к Accessibility (или Skip).

---

## Сборка вручную

```bash
swift build -c release
# .app только через скрипт:
./build.sh
```

---

## Архитектура (кратко)

```
Sources/FingerFocus/
  App/           — SwiftUI, AppDelegate
  Models/        — FocusSession
  Services/      — FocusEnforcer, SpaceManager, PermissionService, …
  UI/Setup/      — SetupView, SpacePickerView
  UI/Session/    — SessionHUDView, CompletionView
  UI/Overlay/    — PunishmentOverlay (NSPanel)
  UI/Theme/      — AppTheme
```

---

## Ограничения

- macOS может не всегда идеально активировать целевое приложение (полноэкранные приложения и т.д.).
- Нет жёсткой блокировки системы: всегда можно закрыть приложение или завершить сессию через HUD.
