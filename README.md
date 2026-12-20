# Моя аптека

Простое приложение для людей 55–75 лет: дневник артериального давления и учёт лекарств.

Подробный отчёт о замысле, экранах и устройстве: [ОТЧЁТ.md](ОТЧЁТ.md).

## Возможности

- Первый запуск с коротким онбордингом
- Дневник давления: ввод кнопками или голосом, история, график, цветовая оценка, экспорт CSV
- Лекарства: список, расписание, отметка «Принял» и её отмена, списание остатка, напоминания по каждому препарату, фото упаковки
- Напоминания о измерении давления и приёме препаратов, в том числе после перезагрузки телефона
- Резервная копия всех записей, загрузка копии и очистка данных
- Экран «О приложении и данных»
- Крупный шрифт, большие кнопки, светлая и тёмная темы
- Данные хранятся только на устройстве (Hive)

Текст для карточки RuStore: [RUSTORE.md](RUSTORE.md).

## Запуск в WSL

Нужен Flutter 3.50 (стабильный канал) или новее.

```bash
export PATH="$HOME/sdk/flutter/bin:$PATH"
flutter pub get
flutter test
```

## Сборка Android в Android Studio (Windows)

Так же, как Home Flow и «Поиск животных»: открывать корень проекта, не папку `android`. Рабочая копия лежит рядом: `C:\Users\valer\AndroidStudioProjects\my_pharmacy`. Flutter для неё — `C:\flutter-3.50.0` (Dart 3.14). Общий `C:\flutter` не использовать. Android SDK: `C:\Users\valer\AppData\Local\Android\sdk`.

`android/local.properties` указывает на эти пути и в git не входит. Пакет: `ru.mypharmacy.my_pharmacy`.

Ключ подписи создаётся один раз. Файлы `*.jks` и `key.properties` в репозиторий не класть.

```bat
cd C:\Users\valer\AndroidStudioProjects\my_pharmacy\android
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias mypharmacy
```

Скопируйте `android\key.properties.example` в `android\key.properties` и впишите пароли. Пока файла нет, release подписывается debug-ключом.

```bat
cd C:\Users\valer\AndroidStudioProjects\my_pharmacy
C:\flutter-3.50.0\bin\flutter.bat pub get
C:\flutter-3.50.0\bin\flutter.bat build apk --debug
```

Готовый debug APK: `build\app\outputs\flutter-apk\app-debug.apk`.

Для RuStore:

```bat
C:\flutter-3.50.0\bin\flutter.bat build appbundle --release
```

Готовый файл: `build\app\outputs\bundle\release\app-release.aab`.

Если код менялся в WSL, перед сборкой снова скопируйте проект в `AndroidStudioProjects\my_pharmacy`. Файл `android\local.properties` на Windows не затирайте: в нём пути `C:\flutter-3.50.0` и Android SDK.

## Важно

Цвет давления — ориентир для дневника, а не диагноз. При плохом самочувствии обратитесь к врачу.
