---
description: Перевіряє повноту проєкту, успішність CI-збірки, GitHub Actions workflow та відсутність заборонених відстежуваних артефактів.
agent: build-engineer
---

# Призначення

Виконай read-only аудит проєкту та сформуй звіт за кожним критерієм. Не виправляй помилки й не видаляй файли. Не змінюй жодного вихідного або відстежуваного Git-файлу проєкту. Єдиний дозволений побічний ефект — запуск `bash scripts/ci.sh`, який може створити лише ігноровані Git-артефакти: `.venv/`, `build/`, `dist/` і кеші.

## Передумови

- Поточна папка має бути коренем Git-репозиторію. Перевір:

  ```sh
  git rev-parse --is-inside-work-tree
  test -z "$(git rev-parse --show-cdup)"
  ```

- Якщо перша команда не виводить `true` або друга команда завершується з ненульовим кодом, зупинись і виведи точний текст з розділу «Повідомлення про помилку».
- Відсутність окремих файлів або невдала перевірка — це пункт звіту «НЕ ПРОЙДЕНО», а не привід переривати решту перевірок.

## Дії

1. Перевір manifest `.github/agents/build-engineer.agent.md`: файл існує та містить заголовки `Роль`, `Заборонені дії`, `Критерії успішного завершення`. Для кожного заголовка допускай один або два символи `#`.
2. Для кожного skill перевір існування файлу та заголовки `Призначення`, `Вхід`, `Вихід`, `Перевірки`; для кожного допускай один або два символи `#`. Для `Призначення` і `Вхід` вимагай точний збіг; для `Вихід` і `Перевірки` — збіг за префіксом:
   - `.github/skills/project-scaffold/SKILL.md`
   - `.github/skills/build-and-test/SKILL.md`
   - `.github/skills/github-actions/SKILL.md`
3. Перевір існування всіх шести prompt-файлів:
   - `.github/prompts/git-init.prompt.md`
   - `.github/prompts/create-project.prompt.md`
   - `.github/prompts/create-build.prompt.md`
   - `.github/prompts/create-actions.prompt.md`
   - `.github/prompts/check.prompt.md`
   - `.github/prompts/init.prompt.md`
   
   Також перевір, що `init.prompt.md` посилається саме на ці п'ять етапів у порядку: `git-init` → `create-project` → `create-build` → `create-actions` → `check`.
4. Перевір існування всіх проєктних файлів:
   - `src/hello/main.py`
   - `tests/test_basic_addition.py`
   - `requirements.txt`
   - `pytest.ini`
   - `scripts/run.sh`
   - `scripts/run.bat`
   - `scripts/ci.sh`
   - `scripts/ci.bat`
   - `README.md`
   - `docs/architecture.md`
   - `docs/ai-log.md`
5. Збережи в пам'яті shell поточний diff від `HEAD` для відстежуваних файлів, потім запусти `bash scripts/ci.sh`. Перевір, що команда завершується з кодом `0`. CI має запускати pytest, зокрема `test_basic_addition`; зафіксуй його результат із виводу команди.
6. Після успішної CI-перевірки перевір, що `dist/hello` існує, є виконуваним файлом і друкує рівно `Hello, World!`. Якщо CI-скрипт відсутній або завершився помилкою, познач залежні перевірки як «НЕ ПРОЙДЕНО», не запускай відсутній файл і продовжуй незалежні перевірки.
7. Перевір `.github/workflows/ci.yml`:
   - YAML парситься через `.venv/bin/python` з PyYAML;
   - є рівно один job і matrix містить `ubuntu-latest`, `windows-latest`, `macos-latest`;
   - кроки лише викликають `scripts/ci.sh` або `scripts/ci.bat`, крім checkout та завантаження artifact;
   - немає посилань на secrets чи явних секретних значень.
8. Перевір, що Git не відстежує `.venv/`, `build/`, `dist/`, `__pycache__/`, файли `.env`, `*.pem`, `*.key`.
9. Порівняй diff від `HEAD` з початковим збереженим diff. Якщо він змінився під час CI, познач перевірку незмінності відстежуваних файлів як «НЕ ПРОЙДЕНО». Нічого не виправляй і не повертай назад.
10. Виведи таблицю `перевірка → ПРОЙДЕНО/НЕ ПРОЙДЕНО`, потім рядок `Результат: УСПІХ` або `Результат: ПОМИЛКА` з переліком невдалих пунктів.

## Очікувані файли

Жодних файлів команда не створює або не змінює навмисно. Єдиний дозволений побічний ефект — ігноровані Git-артефакти, створені `bash scripts/ci.sh`: `.venv/`, `build/`, `dist/` і кеші.

## Перевірки (з конкретними командами)

Перевір manifest і skill-файли:

```sh
test -f .github/agents/build-engineer.agent.md
grep -Eq '^#{1,2} Роль$' .github/agents/build-engineer.agent.md
grep -Eq '^#{1,2} Заборонені дії$' .github/agents/build-engineer.agent.md
grep -Eq '^#{1,2} Критерії успішного завершення$' .github/agents/build-engineer.agent.md
for f in .github/skills/project-scaffold/SKILL.md .github/skills/build-and-test/SKILL.md .github/skills/github-actions/SKILL.md; do
  test -f "$f" &&
  grep -Eq '^#{1,2} Призначення$' "$f" &&
  grep -Eq '^#{1,2} Вхід$' "$f" &&
  grep -Eq '^#{1,2} Вихід( |$)' "$f" &&
  grep -Eq '^#{1,2} Перевірки( |$)' "$f" || exit 1
done
```

Перевір prompt-файли, файли проєкту та послідовність у `/init`:

```sh
for f in \
  .github/prompts/git-init.prompt.md \
  .github/prompts/create-project.prompt.md \
  .github/prompts/create-build.prompt.md \
  .github/prompts/create-actions.prompt.md \
  .github/prompts/check.prompt.md \
  .github/prompts/init.prompt.md \
  src/hello/main.py tests/test_basic_addition.py requirements.txt pytest.ini \
  scripts/run.sh scripts/run.bat scripts/ci.sh scripts/ci.bat \
  README.md docs/architecture.md docs/ai-log.md; do
  test -f "$f" || exit 1
done
python3 -c "from pathlib import Path; s=Path('.github/prompts/init.prompt.md').read_text(); p=[s.index(n) for n in ('git-init.prompt.md','create-project.prompt.md','create-build.prompt.md','create-actions.prompt.md','check.prompt.md')]; assert p==sorted(p)"
```

Запусти CI, перевір збірку та переконайся, що CI не змінила diff відстежуваних файлів. Виконуй цей блок лише коли `scripts/ci.sh` існує:

```sh
before="$(git diff --binary HEAD --)"
if bash scripts/ci.sh; then ci_status=0; else ci_status=$?; fi
after="$(git diff --binary HEAD --)"
test "$before" = "$after" || echo "НЕ ПРОЙДЕНО: CI змінила diff відстежуваних файлів"
test "$ci_status" -eq 0
test -x dist/hello
output="$(dist/hello)" && test "$output" = "Hello, World!"
```

Розбір YAML та перевірка структури через PyYAML:

```sh
.venv/bin/python -c "import yaml; d=yaml.safe_load(open('.github/workflows/ci.yml')); jobs=d['jobs']; assert len(jobs)==1; job=jobs[next(iter(jobs))]; assert set(job['strategy']['matrix']['os'])=={'ubuntu-latest','windows-latest','macos-latest'}; steps=job['steps']; assert {'bash scripts/ci.sh', r'scripts\ci.bat'}=={s['run'] for s in steps if 'run' in s}; assert any('actions/checkout@' in s.get('uses','') for s in steps); assert any('actions/upload-artifact@' in s.get('uses','') for s in steps)"
! grep -nE 'secrets\.|gh[pousr]_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}' .github/workflows/ci.yml
```

Перевір відстежувані заборонені артефакти:

```sh
! git ls-files | grep -E '(^|/)(\.venv|build|dist|__pycache__)(/|$)|(^|/)\.env$|(^|/)[^/]*\.(pem|key)$'
```

## Повідомлення про помилку

- Якщо поточна папка не є коренем Git-репозиторію, виведи точно:

  `Помилка: поточна папка не є коренем Git-репозиторію. Перейдіть у корінь репозиторію та повторіть /check.`

- Для кожного невиконаного критерію додай окремий рядок у фінальній таблиці зі статусом `НЕ ПРОЙДЕНО` і назвою/причиною. Не приховуй помилки команд, не запускай автоматичне виправлення та не видавай успішний підсумок, якщо хоча б одна перевірка не пройшла.

## Ідемпотентність

Команда нічого не виправляє, не створює, не редагує і не видаляє у вихідних чи відстежуваних Git-файлах. Повторний запуск перевірок безпечний; дозволено лише повторне створення ігнорованих артефактів запуском `bash scripts/ci.sh`. Не виконуй `git commit`, `git push`, `git reset`, `git clean` чи команди видалення.
