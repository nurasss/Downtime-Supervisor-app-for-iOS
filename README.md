# Downtime Supervisor for iOS

SwiftUI-приложение для контроля простоев, заявок на ремонт, запасных частей и аналитики по технике.

## Что внутри

- Русскоязычный интерфейс
- SwiftUI + SwiftData
- Дашборд с KPI и предупреждениями по обслуживанию
- Учёт техники, заявок и склада
- Экран механика для запроса деталей
- Аналитика по отказам и готовности парка
- Визуальный стиль в духе Liquid Glass

## Структура проекта

- `DowntimeSupervisorIOS/App` — запуск приложения и маршрутизация
- `DowntimeSupervisorIOS/Core` — дизайн-система и расширения
- `DowntimeSupervisorIOS/Domain` — модели, enum, протоколы и use case
- `DowntimeSupervisorIOS/Data` — локальные сущности, мапперы, seed-данные и репозитории
- `DowntimeSupervisorIOS/Features` — экраны и view model
- `DowntimeSupervisorIOSTests` — unit-тесты бизнес-логики

## Требования

- Xcode 15+
- iOS 17+
- Swift 5.9+

## Запуск

1. Откройте `DowntimeSupervisorIOS.xcodeproj` в Xcode.
2. Выберите схему `DowntimeSupervisorIOS`.
3. Выберите симулятор, например `iPhone 15`.
4. Нажмите `Cmd + R`.

Также можно открыть проект из терминала:

```bash
open DowntimeSupervisorIOS.xcodeproj
```

## Демо-доступ

- Логины: `dispatch`, `mechanic`, `warehouse`, `admin`
- Пароль: `admin`

## Текущее состояние

- Основная сборка проекта проходит успешно.
- Интерфейс переведён на русский.
- Дизайн-система обновлена под стеклянный визуальный стиль.
- Тестовый таргет требует отдельной донастройки `Info.plist`, прежде чем `xcodebuild test` сможет выполняться в CI.

## Технологии

- SwiftUI
- SwiftData
- XcodeGen (`project.yml`)

## Репозиторий

GitHub: `https://github.com/nurasss/Downtime-Supervisor-app-for-iOS`
