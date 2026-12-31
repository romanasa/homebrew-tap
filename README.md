# Overtone для Homebrew

[Overtone](https://github.com/romanasa/overtone) — системный параметрический эквалайзер для macOS с профилями наушников и импортом PDF от oratory1990.

Текущая версия — [1.0 RC2](https://github.com/romanasa/overtone/releases/tag/v1.0.0-rc.2), сборка 14. Это предварительный выпуск для тестирования.

## Установка

Нужны macOS 14.4 или новее на Apple Silicon или Intel, [Homebrew](https://brew.sh/), Command Line Tools и права администратора. При переходе с другого способа установки [удалите старую копию](https://github.com/romanasa/overtone/blob/main/docs/guide.md#удаление).

```bash
brew install --cask romanasa/tap/overtone
```

Homebrew подключит этот репозиторий, проверит SHA-256 архива релиза и соберёт Overtone на вашем Mac. Системный установщик запросит пароль администратора для установки приложения, драйвера HAL и службы. Запускайте Homebrew без `sudo`. Сборка использует локальные подписи ad hoc. Нотариального заверения Apple нет.

Перезагрузите Mac, откройте Overtone в «Программах», нажмите ⌘D и выберите наушники. Убавьте громкость, выберите профиль и нажмите «Включить». [Как проверить звук и настроить Bluetooth](https://github.com/romanasa/overtone/blob/main/docs/guide.md).

## Обновление и удаление

Завершите звонки, поставьте музыку на паузу, остановите EQ, выберите физический выход для звука и оповещений и закройте Overtone через ⌘Q. Выберите нужную команду и перезагрузите Mac после изменения драйвера.

| Действие | Команда |
| --- | --- |
| Обновить | `brew upgrade --cask overtone` |
| Удалить приложение, драйвер и службу | `brew uninstall --cask overtone` |
| Отключить репозиторий после удаления | `brew untap romanasa/tap` |

При обновлении с beta 4 удалять приложение вручную не нужно. Пользовательские настройки и профили сохраняются. Если Homebrew ещё не видит новую версию, выполните `brew update` и повторите обновление.

Если вы устанавливали Overtone через `install.sh`, используйте [обновление из Git](https://github.com/romanasa/overtone/blob/main/docs/updating.md). Для установки из пакета возьмите новый пакет со страницы выпуска.

## Выпуск новой версии

После публикации релиза Overtone обновите `version` и `sha256` в [Casks/overtone.rb](Casks/overtone.rb). Укажите SHA-256 исходного архива `archive/refs/tags/v<версия>.tar.gz`. Сверьте содержимое с тегом. Перед слиянием запустите [Overtone Homebrew](https://github.com/romanasa/homebrew-tap/actions/workflows/homebrew.yml) вручную для ветки с новой версией. На каждой архитектуре тест устанавливает публичную версию, заменяет рецепт только на временном Mac и выполняет `brew upgrade --cask overtone`. После слияния проверяются чистая установка, запуск, переустановка и удаление из публичного Tap.
