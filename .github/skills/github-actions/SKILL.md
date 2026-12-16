---
name: github-actions
description: Створює GitHub Actions workflow для кросплатформного CI через наявні скрипти; застосовуй після підготовки scripts/ci.sh і scripts/ci.bat.
---

# Призначення

Цей skill описує створення мінімального GitHub Actions workflow, що запускає наявні CI-скрипти на Linux, Windows і macOS та завантажує зібраний виконуваний файл як artifact.

## Коли застосовувати

Застосовуй під час виконання `/create-actions`, після створення й перевірки `scripts/ci.sh` та `scripts/ci.bat`.

## Вхід

- Наявний `scripts/ci.sh`.
- Наявний `scripts/ci.bat`.
- Цільові гілки: `develop` і `master`.

## Вихід (файли)

- `.github/workflows/ci.yml`:
  - trigger `push` і `pull_request` для гілок `develop` та `master`;
  - `permissions: contents: read`;
  - один job з `strategy.fail-fast: false` і `strategy.matrix.os`: `ubuntu-latest`, `windows-latest`, `macos-latest`;
  - кроки checkout, запуск платформо-відповідного CI-скрипту та `actions/upload-artifact`;
  - назва artifact містить назву ОС; шлях artifact відповідає виконуваному файлу в `dist/` (`hello` на Linux/macOS, `hello.exe` на Windows).

Workflow не повинен містити секретів або значень, схожих на токени чи паролі.

## Кроки

1. Переконайся, що обидва CI-скрипти існують; якщо ні, зупинись і повідом, що спершу потрібен `/create-build`.
2. Перевір наявний `.github/workflows/ci.yml`, якщо він існує. Не перезаписуй відповідний вимогам файл і не створюй дублікат; за несумісного вмісту повідом про конфлікт.
3. Створи лише відсутній `ci.yml` з `push` та `pull_request` для `develop` і `master`, правами `contents: read` та одним matrix job з `fail-fast: false`.
4. Додай крок `actions/checkout`, а потім умовні кроки: на Windows — `scripts\ci.bat`, на Ubuntu/macOS — `bash scripts/ci.sh`.
5. Після успішного CI завантаж artifact через `actions/upload-artifact`, використовуючи назву, що містить `${{ matrix.os }}`, і платформо-відповідний файл із `dist/`.
6. Переконайся, що workflow лише викликає CI-скрипти для тестування та збірки, а сам не дублює їхні команди.

## Перевірки (з конкретними командами)

Перевір, що файл синтаксично розбирається PyYAML:

```sh
python3 -c "import yaml; yaml.safe_load(open('.github/workflows/ci.yml'))"
```

Перевір матрицю та структуру workflow:

```sh
python3 -c "import yaml; d=yaml.safe_load(open('.github/workflows/ci.yml')); jobs=d['jobs']; assert len(jobs)==1; assert set(jobs[next(iter(jobs))]['strategy']['matrix']['os'])=={'ubuntu-latest','windows-latest','macos-latest'}"
```

Також вручну перевір, що є обидва triggers і два branches, `permissions.contents` має значення `read`, кожна ОС запускає належний скрипт, крок upload використовує `dist/`, а секретів у файлі немає.

## Типовий сценарій помилки та що робити

Якщо YAML не парситься, повідом про помилку парсера та виправляй лише щойно створений файл або мінімальну ділянку, не перезаписуючи несумісний наявний workflow. Якщо matrix або умовний крок не відповідає ОС, не заявляй про успіх; наведи конкретну невідповідність і зупинись, якщо для виправлення потрібно перезаписати наявну конфігурацію.

## Приклад входу та очікуваний результат

**Вхід:** наявні `scripts/ci.sh` і `scripts/ci.bat`.

**Очікуваний результат:** створено `.github/workflows/ci.yml` з одним job для трьох ОС, запуском відповідного скрипту та завантаженням виконуваного файлу з `dist/` в artifact з назвою, що містить назву ОС; YAML парситься, секретів немає.
