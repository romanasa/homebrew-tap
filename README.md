# Overtone для Homebrew

[Overtone](https://github.com/romanasa/overtone) — системный параметрический эквалайзер для macOS с профилями наушников и импортом PDF от oratory1990.

## Установка

Нужны macOS 14.4 или новее на Apple Silicon или Intel, [Homebrew](https://brew.sh/), Command Line Tools и права администратора. При переходе с другого способа установки [удалите старую копию](https://github.com/romanasa/overtone/blob/main/docs/guide.md#удаление).

```bash
brew install --cask romanasa/tap/overtone
```

Homebrew подключит этот репозиторий, проверит SHA-256 архива релиза и соберёт Overtone на вашем Mac. Системный установщик запросит пароль администратора для установки приложения, драйвера HAL и службы. Запускайте Homebrew без `sudo`. Сборка использует локальные подписи ad hoc. Нотариального заверения Apple нет.

Перезагрузите Mac, откройте Overtone в «Программах», нажмите ⌘D и выберите наушники. Убавьте громкость, выберите профиль и нажмите «Включить». [Как проверить звук и настроить Bluetooth](https://github.com/romanasa/overtone/blob/main/docs/guide.md).

## Обновление и удаление

Остановите EQ, выберите физический выход и закройте Overtone через ⌘Q. Выберите нужную команду и перезагрузите Mac после изменения драйвера.

| Действие | Команда |
| --- | --- |
| Обновить | `brew upgrade --cask overtone` |
| Удалить приложение, драйвер и службу | `brew uninstall --cask overtone` |
| Отключить репозиторий после удаления | `brew untap romanasa/tap` |

Пользовательские настройки и профили сохраняются.

## Выпуск новой версии

После публикации релиза Overtone обновите `version` и `sha256` в [Casks/overtone.rb](Casks/overtone.rb). Укажите SHA-256 исходного архива `archive/refs/tags/v<версия>.tar.gz`. Сверьте содержимое с тегом. В GitHub Actions проверьте установку, запуск, переустановку и удаление на обеих архитектурах.
