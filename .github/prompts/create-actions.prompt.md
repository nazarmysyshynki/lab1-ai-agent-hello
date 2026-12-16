---
description: Створює кросплатформний GitHub Actions workflow за skill github-actions.
agent: build-engineer
---

# Призначення

Створи GitHub Actions workflow, який використовує готові CI-скрипти для Linux, Windows і macOS та завантажує зібраний artifact.

## Передумови

Перевір наявність обох CI-скриптів:

```sh
test -f scripts/ci.sh
test -f scripts/ci.bat
```

Якщо будь-який файл відсутній, зупинись і виведи відповідне точне повідомлення з розділу «Повідомлення про помилку».

## Дії

1. Прочитай `.github/skills/github-actions/SKILL.md` і дотримуйся його вказівок.
2. Переглянь `.github/workflows/ci.yml`, якщо він існує. Якщо він відповідає вимогам, залиш без змін. Якщо конфліктує, не перезаписуй його та повідом про помилку.
3. Створи лише відсутній `.github/workflows/ci.yml` з такими вимогами:
   - `push` і `pull_request` до гілок `develop` та `master`;
   - `permissions: contents: read`;
   - один job із `strategy.fail-fast: false` і matrix `ubuntu-latest`, `windows-latest`, `macos-latest`;
   - крок `actions/checkout`;
   - на Windows запускай `scripts\ci.bat`, на Linux і macOS — `bash scripts/ci.sh`;
   - після успішного CI завантажуй виконуваний файл з `dist/` через `actions/upload-artifact`; назва artifact має містити назву ОС.
4. У workflow не дублюй команди тестування чи збірки, не додавай секретів, токенів або паролів.

## Очікувані файли

- `.github/workflows/ci.yml`

## Перевірки (з конкретними командами)

Вибери Python для перевірки YAML: якщо каталог `.venv` існує — використовуй `.venv/bin/python`, інакше `python3`. Якщо обраний Python має модуль `yaml`, перевір розбір:

```sh
if [ -d .venv ]; then PYTHON=.venv/bin/python; else PYTHON=python3; fi
if "$PYTHON" -c "import yaml" >/dev/null 2>&1; then
  "$PYTHON" -c "import yaml; d=yaml.safe_load(open('.github/workflows/ci.yml')); jobs=d['jobs']; assert len(jobs)==1; assert jobs[next(iter(jobs))]['strategy']['matrix']['os']==['ubuntu-latest','windows-latest','macos-latest']"
else
  echo "Перевірку YAML відкладено до /check: модуль yaml недоступний."
fi
```

Переконайся, що всі три runner-и присутні у файлі:

```sh
grep -q 'ubuntu-latest' .github/workflows/ci.yml
grep -q 'windows-latest' .github/workflows/ci.yml
grep -q 'macos-latest' .github/workflows/ci.yml
```

Перевір, що ці значення розміщені саме в `strategy.matrix.os`, а не лише в іншій частині workflow.

Перевір, що workflow не містить посилань на GitHub Secrets або очевидних значень секретів:

```sh
! grep -nE 'secrets\.|gh[pousr]_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}' .github/workflows/ci.yml
```

Також перевір, що job викликає відповідні CI-скрипти, має один job і завантажує artifact із `dist/`.

## Повідомлення про помилку

- Якщо `scripts/ci.sh` відсутній, виведи точно:

  `Помилка: не знайдено scripts/ci.sh. Спочатку виконайте /create-build.`

- Якщо `scripts/ci.bat` відсутній, виведи точно:

  `Помилка: не знайдено scripts/ci.bat. Спочатку виконайте /create-build.`

- Якщо наявний workflow конфліктує з вимогами, виведи точно:

  `Помилка: наявний .github/workflows/ci.yml не відповідає вимогам. Файл не перезаписувався; перевірте його вручну.`

- Якщо YAML-парсер доступний, але розбір завершується помилкою, виведи точно:

  `Помилка: .github/workflows/ci.yml містить некоректний YAML. Перевірте синтаксис; наявний несумісний файл не перезаписуйте.`

- Якщо матриця не містить усі три ОС або перевірка виявляє секрет, виведи точно:

  `Помилка: перевірка workflow не пройшла. Переконайтеся, що є всі три ОС і у файлі немає секретів.`

## Ідемпотентність

Повторний запуск не змінює workflow, що вже відповідає вимогам, і не створює альтернативних файлів workflow. Не видаляй файли та не виконуй `git commit`, `git push`, `git reset` чи `git clean`.
