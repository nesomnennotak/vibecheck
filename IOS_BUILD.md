# Как собрать IPA для iPhone 🍎

Коротко: **на Windows IPA собрать нельзя** — компиляция и подпись iOS-приложения
требуют Xcode, а Xcode существует только для macOS. Но есть три рабочих маршрута.
Всё для них в репозитории уже подготовлено: разрешения камеры/галереи прописаны
в `ios/Runner/Info.plist`, bundle id — `com.vibecheck.vibe_check`, CI-workflow —
`.github/workflows/build-ios-ipa.yml`.

---

## Маршрут 1. Любой Mac (самый прямой)

Подойдёт: Mac друга, б/у Mac mini M1/M2 (~25–35 тыс. ₽), почасовая аренда
(MacinCloud, MacStadium, Scaleway — от ~$1/час).

```bash
# На Mac:
xcode-select --install          # или полный Xcode из App Store
sudo xcodebuild -license accept
flutter doctor                  # убедиться, что iOS toolchain зелёный
cd vibe_check
flutter pub get
open ios/Runner.xcworkspace     # один раз: Xcode → Signing → выбрать Apple ID
flutter build ipa --export-method development
# IPA появится в build/ios/ipa/
```

Установка на iPhone:
- **Бесплатный Apple ID**: профиль живёт 7 дней, до 3 приложений. ставится
  через Xcode (Window → Devices and Simulators), Apple Configurator 2
  или Sideloadly.
- **Платный аккаунт** ($99/год): TestFlight / App Store / prolonged signing.

## Маршрут 2. GitHub Actions — сборка без Mac (рекомендую)

Компиляция уходит в облако GitHub (macOS-раннеры бесплатны для публичных
репозиториев; для приватных ~2000 мин/мес, macOS-минуты тарифицируются ×10).

1. Запушить проект на GitHub (`git init && git remote add origin ... && git push`).
2. Workflow `.github/workflows/build-ios-ipa.yml` отработает на push в `main`
   или вручную (Actions → Build iOS IPA → Run workflow).
3. Скачать artifact `vibecheck-ios-unsigned` из раздела Actions (zip с IPA).
4. **На Windows** подписать и поставить на iPhone через **Sideloadly** или
   **AltStore** с обычным Apple ID — Mac для установки не нужен:
   - скачать Sideloadly (sideloadly.io), подключить iPhone по USB;
   - перетащить IPA, ввести Apple ID, нажать Start;
   - на телефоне: Настройки → Основные → VPN и управление устройством →
     доверителю профиля.
   - ограничение бесплатного Apple ID: 7 дней, потом переподпись
     (AltStore делает это сам по Wi-Fi).

Workflow гоняет `flutter analyze` + `flutter test` перед сборкой, так что
сломанный на iOS не уедет в artifact.

## Маршрут 3. Платный Apple Developer + TestFlight (продакшн)

Аккаунт $99/год. Дальше два варианта:
- **Xcode Cloud / fastlane в CI**: подписанные архивы улетают в TestFlight,
  приложение ставится на iPhone через TestFlight без всяких Sideloadly и
  7-дневных ограничений. В workflow нужно добавить secrets с сертификатом
  и provisioning profile (шаг signing помечен комментарием).
- **App Store**: ревью Apple, но это уже отдельный квест.

---

## Чек-лист «что уже готово в репозитории»

- [x] `ios/Runner/Info.plist`: `NSCameraUsageDescription`,
      `NSPhotoLibraryUsageDescription`, имя «Вайбчек»
- [x] Bundle id: `com.vibecheck.vibe_check`
- [x] CI-workflow для сборки IPA на macOS-раннере
- [x] Тесты и analyze зелёные — CI не соберёт сломанное

## Частые вопросы

**Можно ли вообще без Mac и без GitHub?** Да, но только через аренду Mac
(маршрут 1 на чужом железе) — кросспилить Flutter-приложение под iOS на
Windows невозможно.

**Почему бесплатный Apple ID живёт 7 дней?** Так Apple ограничивает
бесплатные сертификаты подписи. Лечится переподписью (AltStore/Sideloadly)
или платным аккаунтом.

**Где взять IPA без CI?** Только на macOS: `flutter build ipa` или
Xcode → Product → Archive → Distribute App.