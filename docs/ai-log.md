# Журнал взаємодії з AI

Лабораторна робота №1, варіант 14 (Python, venv + скрипт запуску, pytest)
Виконав: Мисишин Назар Русланович, КІ-409
Інструмент: GitHub Copilot Chat у VS Code (режим Agent)

| № | Запит до AI | Результат / важлива відповідь | Помилка та її виправлення |
|---|-------------|-------------------------------|---------------------------|
| 1 | Запит на створення README.md і docs/architecture.md (опис агента, skills, commands, оркестратора) | Copilot створив README.md та docs/architecture.md | — |
| 2 | Запит на виправлення docs/architecture.md: /git-init має створювати або оновлювати .gitignore та показувати git status | Copilot оновив опис /git-init, таблицю етапів і таблицю файлів | У першій версії (запит 1) .gitignore віднесено до /create-project, а /git-init описано нечітко, що суперечить методичці. Виправлено запитом 2. |
| 3 | Запит на створення manifest build-engineer.agent.md (роль, область відповідальності, правила, заборони, критерії завершення) | Copilot створив .github/agents/build-engineer.agent.md | — |