# NLB — Non-Linear Book (Java): редактор NLBB, библиотека NLBL, веб-плеер NLBW

## Командное взаимодействие

Канонические документы закреплены на принятом коммите NLBNavigator.

- [Каноническая политика общения команды NLB](https://github.com/Antokolos/NLBNavigator/blob/ad7c96ec37f4d90305a1e55bce63a08f1845652b/docs/team-protocol/POLICY.md).
- [Указатель протокола NLB v1](https://github.com/Antokolos/NLBNavigator/blob/ad7c96ec37f4d90305a1e55bce63a08f1845652b/docs/team-protocol/README.md).

До отдельного решения Владельца протокол v1 не активирован. Роль определяется доверенной инициализацией. Ссылки не меняют полномочия, порядок согласований или локальные правила NLB.

### Язык работы

- С Владельцем общайся кратко по-русски. Описания GitHub PR и Issue в NLB и NLBNavigator
  пиши на русском, в том числе от имени агента. Для описаний действует это специальное правило.
- Сообщения между агентами, отчёты агентов, прочие новые материалы для агентов в GitHub
  и сообщения новых коммитов пиши на английском.
- Обычную локальную документацию проекта веди на русском. Новые комментарии в коде
  NLB и NLBNavigator можно писать на английском или русском.
- Сохраняй исторические тексты, существующие комментарии, цитаты и исходные байты доказательств.

Эти языковые правила действуют независимо от активации протокола v1.

## Модули (Maven, Java 21; корневой `pom.xml`)
- **NLBL** — библиотека: модель книги (`com.nlbhub.nlb.api`, `domain`: `NonLinearBookImpl`,
  `PageImpl`, `ObjImpl`, `LinkImpl`, `ModificationImpl`, `VariableImpl`, `MediaFileImpl`),
  чтение/запись каталога книги, выражения (в редакторе — проверка формул: Rhino ищет имена
  переменных, `ScriptEngineManager`/Nashorn вычисляет; в плеере — свой вычислитель
  `player/Expression` с семантикой `cparse`, а не JavaScript), экспортёры
  (`domain/export`: `ExportManager`, `STEADExportManager`, `VNSTEADExportManager`, QSP, URQ,
  ChoiceScript, ASM, текст, HTML/PDF…).
- **NLBB** — редактор (Swing, piccolo2d, swingx). Встраивает веб-плеер NLBW: `MainFrame` кладёт
  книгу в `Launcher.putNLBInMemoryToCache` и открывает `http://localhost:8111/play/?book=…`.
  Media Library: «Downscale...» — уменьшение картинок группой с общим коэффициентом (ядро —
  `util/ImageDownscaler` в NLBL, диалог — `DialogDownscaleImages`; `docs/image-downscale.md`).
  «Screen preview...» в свойствах страницы и объекта — экран VN как в игре (раскладка —
  `domain/ScreenLayout`, положение объектов — `domain/ScreenPlacement`, общее с экспортом и
  веб-плеером; окно — `DialogScreenPreview`; `docs/screen-preview.md`).
  Размер экрана книги (файл `screen`, 16:9: 1280×720 … 3840×2160, по умолчанию 1920×1080) —
  `api/ScreenSize`, «Screen» в свойствах книги с пересчётом смещений объектов;
  `docs/screen-size.md`; экспорт подгоняет тему INSTEAD (`domain/export/ThemeScaler`, `nlb:px`
  в модулях), веб-плеер и NLBNavigator — `bookScale` темы.
  История версий (кнопка с часами, сообщение после Commit) — коммиты и их изменения словами
  книги, переход к элементу на схеме и возврат поля как было (ядро — `vcs/GitHistory`, `domain/BookHistory`; окно — `DialogHistory`;
  `docs/history.md`).
- **NLBW** — веб-плеер на Jetty (ee10): ядро плеера — пакет `com.nlbhub.nlb.player` в NLBL,
  веб-слой — `web/player` (`PlayerServlet` на `/play/*`: REST JSON, медиа, тема; `BookLibrary`,
  `WebSession`, `ScreenTheme`, `PlayerServer`; проверка экспортов ChoiceScript, jsIQ2, QSP, URQ, AXMA, AXMA JS и INSTEAD (INSTEAD-em из выпуска, `instead-em.yml`) в браузере —
  `web/preview`, `/preview/`, кнопка редактора и `export-preview.sh`), клиент — `resources/.../player/client`
  (`screen.js` — экран VN и STANDARD как GameScreen NLBNavigator). Темы INSTEAD:
  `res/instead/themes/default` (базовая) и `res/vnstead/themes/default` (тема игры, она же —
  тема экспорта). Здесь же лежат ресурсы экспорта в INSTEAD: `res/vnstead/modules/nlb.lua`,
  `vn.lua`, `paginator.lua`, `gobj.lua`…, и настройки экспорта `cfg/config.xml`. Устройство и
  история — `docs/web-player.md`.

Сборка: `mvn -q -DskipTests package` (из корня). Тесты — `mvn test`. Дистрибутив со встроенной
Java — `build.sh` / `build.bat` (папка `dist`); на машине без Java и Maven —
`bootstrap.sh` / `bootstrap.bat` (скачивают Eclipse Temurin 21.0.13.1+2 и Maven 3.9.9 в `.tools`, проверка —
`.github/workflows/bootstrap.yml`). Версия проекта при сборке не меняется; повысить —
`bump-version.sh` / `bump-version.bat` (без параметра — последний номер, `minor` — 1.0.6 -> 1.1.0,
`major` — 1.0.6 -> 2.0.0, или версия явно: `bump-version.sh 1.2.3-SNAPSHOT`).
CI — `.github/workflows/ci.yml`: `mvn package` с тестами на каждый PR и push в `master` (Linux — обязательная
проверка «Build and test», и Windows: пути через «\» — `GitAdapter.gitPath`; проверки путей в
тестах — без расчёта на «/»); тестовые
книги для него (и локально) — `tools/player-reference/fetch-books.sh --with-media` в `NLB_TEST_BOOKS`
(без книг тесты, которым они нужны, пропускаются).
Выпуск — `.github/workflows/release.yml` (Actions -> Release -> Run workflow): версия из `pom.xml`
без `-SNAPSHOT`, тесты, дистрибутивы на Windows x64, Linux x64, macOS arm64 и Intel, черновик
выпуска `vX.Y.Z` с архивами и PR со следующей версией разработки. `master` защищён правилами
(только через PR, CI «Build and test» обязателен).

### Сборка в облачной сессии Claude
NLBB зависит от библиотек форм IntelliJ (`java-gui-forms-rt`, `java-compiler-ant-tasks`), которые
есть только в репозиториях JetBrains. В облачной среде они доступны только через прокси среды, а
Maven по умолчанию ходит в сеть напрямую. Порт прокси меняется в каждой сессии, поэтому в начале
сессии, перед первой сборкой, создать `~/.m2/settings.xml` (Maven Central — напрямую, через прокси
он отвечает 429):

```bash
P=${HTTPS_PROXY#*://}; P=${P##*@}; P=${P%/}; H=${P%:*}; PORT=${P##*:}
NP='localhost|127.0.0.1|repo.maven.apache.org|repo1.maven.org'
mkdir -p ~/.m2 && cat > ~/.m2/settings.xml <<XML
<settings><proxies>
  <proxy><id>ccr-https</id><active>true</active><protocol>https</protocol><host>$H</host><port>$PORT</port><nonProxyHosts>$NP</nonProxyHosts></proxy>
  <proxy><id>ccr-http</id><active>true</active><protocol>http</protocol><host>$H</host><port>$PORT</port><nonProxyHosts>$NP</nonProxyHosts></proxy>
</proxies></settings>
XML
```

Если прошлая попытка сборки упала, Maven кэширует неудачу — запускать с `-U`.
В сетевых настройках среды (Allowed domains) должны быть разрешены: `www.jetbrains.com`,
`cache-redirector.jetbrains.com`, `d2cico3c979uwg.cloudfront.net`,
`artifacts-caching-proxy.aws.intellij.net` (на последние два JetBrains перенаправляет загрузку;
если адрес сменится, сборка назовёт новый в ошибке — попросить владельца добавить его).
Редактор можно запустить без экрана для проверки: `xvfb-run -a sh dist/run.sh novcs`,
скриншот — `import -window root файл.png` (ImageMagick) внутри того же `xvfb-run`.

## Главная задача: полноценный веб-плеер на Java (NLBW)
Прежний веб-плеер был отладочным инструментом редактора (навигация через `History`/
`DecisionPoint` и `NonLinearBookImpl.createFilteredPage`, общий `static` журнал, вывод — XML +
XSL); он заменён новым и удалён (этапы 1–7, `docs/web-player.md`). Задача — плеер, который
играет книги так же полно, как экспорт в INSTEAD: **все виды модификаций, внутренние и внешние модули (подмодули),
автопереходы (autowired), объекты и инвентарь (взять/применить/контейнеры), теги, таймеры
страниц, достижения, сохранения, темы VN и STANDARD, картинки/анимация/звук/музыка, языки
книги**. Реализация — целиком на Java, без Emscripten/WebAssembly. Один в один с C++-плеером
быть не обязано, но поддержка всех возможностей книги — обязательна.

Сначала — аудит: что из этого уже есть в NLBW/NLBL, что частично, чего нет. План — этапами
с критериями приёмки; большие этапы — отдельными коммитами/PR.

### Что считать правильным поведением (по убыванию)
1. **Экспорт в INSTEAD** — книги реально играли через него: `nlb.lua` (NLBW/res/vnstead/modules)
   + `ExportManager` (диспетчеризация модификаций) + `STEADExportManager` /
   `VNSTEADExportManager` (что и как генерируется). Это эталон семантики.
2. **NLBNavigator** (github.com/Antokolos/NLBNavigator, ветка `main`) — C++-плеер, в котором эта
   семантика уже реализована, проверена и сверена с INSTEAD. Это **исполняемая спецификация**:
   при вопросе «как должно работать» смотреть там:
   - `Source/NLBReader/.../PlayerEngine.{h,cpp}` — навигация, автопереходы, модули, события;
   - `PlayerContext` — состояние (переменные, списки, контейнеры, теги, достижения, снимки);
   - `ModificationInterpreter` — все виды модификаций, выражения, картинки/звук с условиями;
   - `Source/NLBPresentation/.../Session`, `GameScreen`, `ScreenModel` — модель экрана VN/
     STANDARD, порции текста, экран вариантов, инвентарь, меню, сохранения, озвучка;
   - `docs/*.md` — описания решений.
3. Встроенный старый веб-плеер NLBW — **не** эталон (базовый и неполный).

### Осознанные решения NLBNavigator (сохранить и в Java)
- GOTO в модификациях ссылки важнее цели ссылки; страница, которую сразу покидают по
  автоссылке, всё равно показывает свой текст; игра окончена, только когда ходов не осталось.
- Ответ на действие виден и после перехода автоссылкой/GOTO — перед текстом новой страницы (в VN
  — порцией после её текста), хотя INSTEAD его теряет: в «Слуге Ра» автоссылка импланта сразу
  уводила в «Больно вам, больно», и текст действия (щелчок по панно) не успевали прочитать. Не
  показывается только ответ, дословно совпадающий с текстом новой страницы («Шапочка»).
- Экран вариантов VN: щелчок мимо вариантов закрывает его и возвращает к тексту страницы —
  перечитать; следующий щелчок снова открывает варианты (`GameScreen::click` в NLBNavigator,
  `screen.js` в NLBW). В VN-INSTEAD так нельзя — отличие осознанное: варианты закрывают текст.
- Таймер страницы тикает раз в ход.
- Достижения сохраняются между прохождениями (как в INSTEAD).
- Порции текста VN — как `VNSTEADExportManager.getPreprocessedChunks`: строка текста — порция;
  длинная — по предложениям (порция > 100 символов, хвост до 330 — к последней); листание
  никогда не повторяет прочитанное.
- Озвучка по фразам: SFX-звуки страницы через `;` — по одному на порцию, **в порядке поля**
  (в `nlb.lua` очередь — стек, фразы шли с конца; это ошибка, не повторять). Флаг SFX у файла —
  файл `.flag` рядом с ним.
- Пресеты медиа `.preset` (DEFAULT/COMPRESSED/NOCHANGE), условия `.constrid`, переадресации
  `.redirect` — привязаны к имени файла.
- Тексты по умолчанию (game-inv, game-nouse) и needs-action-count — из настроек экспорта
  (`cfg/config.xml`, раздел `<export>`).

### Пожелания к устройству
- Ядро плеера — без веба (например, пакет `com.nlbhub.nlb.player` в NLBL): состояние сессии,
  ход, модель экрана. NLBW — тонкий слой: REST (JSON) + клиент на HTML/CSS/JS, который рисует
  модель экрана (VN и STANDARD).
- Состояние — на сессию игрока, не `static`; несколько игроков одновременно.
- Сохранения — сериализуемый снимок состояния (JSON).
- Медиа — отдача файлов книги по HTTP; формат пакета `.nlbpack` описан в NLBNavigator
  (`Source/NLBCore/.../util/BookPack.cpp`, `docs/pack.md`) — поддержать чтение.
- Тесты: JUnit на модификации и навигацию; приёмка — сравнение журнала прохождения с C++
  (`nlb_main`/`nlb_sdl --log` в NLBNavigator пишут текст страниц, объекты, инвентарь и выбор).

## Правила
- Не ломать редактор NLBB и экспорт: веб-плеер развивается рядом.
- Модель книги и формат каталога книги менять только с совместимостью со старыми книгами.
- Тестовые книги — см. ниже; если для проверки нужна другая книга — попросить владельца.

## Тестовые книги — github.com/nlbproject
Книги NLB (каталоги, полный набор картинок) и их экспорты в INSTEAD (эталон для сверки).
**Внешние модули подключены подмодулями git** — без `--recurse-submodules` их каталоги
`modules/` пустые, и книга играет неправильно:
```
git clone --recurse-submodules https://github.com/nlbproject/<книга>.git
```

| книга | что проверяет | экспорт INSTEAD |
|---|---|---|
| `bookU` | маленькая, внутренний подмодуль; есть сценарий прохождения и сверка с INSTEAD | — |
| `servant-of-ra` | STANDARD, объекты и инвентарь, применение предметов | `instead-servant-of-ra` |
| `barbarian_caves_demo` | VN, en+ru, выбор навыков объектами на старте, внешняя игра (`play_bp_*`) | `instead-barbarian_caves_demo` |
| `wild-island-quest` | VN, en+ru, 6 внутренних модулей, инвентарь, длинные варианты | `instead-wild-island-quest` |
| `wolfman` («Am I a monster?» / «Я -- монстр») | VN, en+ru, 7 внутренних модулей, проходится до конца | `instead-am_i_a_monster_vn` |
| `chaperonrougehub` | VN-хаб, en+ru, достижения; внешние модули в три уровня: `chaperon_filling_hub` -> `chaperon_forest_hub`, `chaperon_tutorial` (тема STANDARD) | `instead-chaperon_new` |
| `Frontier` | большая (431 страница, 2838 картинок), ru; внешние модули `frontierwarriors`, `sabotage`, `waspsnest` | `instead-frontier` |

Модули «Шапочки» и «Фронтира» лежат и отдельными репозиториями — то же содержимое, что
приходит подмодулями.
