# Jaz Office — наши слова в русском и казахском интерфейсе (переводы LibreOffice)
# 1) Имена модулей (латиница без надстрочных знаков): Writer → Matin, Calc → Keste, Impress → Korme, Draw → Syzba, Math → Esep, Base → Jinaq;
#    «%PRODUCTNAME Writer» и «LibreOffice Writer» → «Jaz Matin».
#    Не трогает названия старых форматов («Writer 8», «Draw 6»), «Corel Draw», «Option Base», «Impress Remote».
# 2) Тексты окна «О программе» (описание, разработчик, авторские права, «на основе LibreOffice»).
# 3) Переводы новых строк, которые добавляет ядро Jaz (название языка «Русский (Казахстан)»).
# 4) Названия на ленте и имена функций, как в Word и Excel (Keste: вкладка «Формулы», группы «Библиотека функций», «Определённые имена», «Зависимости формул»).
# 5) Стартовая страница: «Документ Matin», «Таблица Keste», «Презентация Korme»… — именительный падеж; подпись «Язык интерфейса:» (правка 0038).
#    Центр Jaz Office (правка 0048): поиск, фильтры по программам и времени, порядок, «Ещё в Jaz Office:».
# Меняет только переводы (msgstr) в <диск>:\jaz\core\translations\source\ru и \kk, включая справку
# (в справке — только текст, разметку <...> не трогает).
# Работает один раз на каждую версию этого файла: если файл изменился — возвращает исходные переводы (git),
# применяет правила заново и заставляет сборку пересобрать файлы переводов (.mo). Вызывается из build.ps1.
param([Parameter(Mandatory = $true)][string]$Src)

$stamp = Join-Path $Src '.jaz-names.stamp'
# 17.12.2026: в отметку входит и версия переводов LibreOffice (translations). 09.12 переводы сменились (26.8.3.1),
# а отметка осталась прежней — правила не применились, и Matin/Keste/Korme собрались с русскими и казахскими
# словами LibreOffice (в том числе подсказка ярлыка «LibreOffice — офисный пакет… The Document Foundation»).
# Еще одна страховка: если в ru\scp2\source\ooo.po нет «Jaz Office», правила применяются заново.
$trHead = ''
try { $trHead = [string](& git -C (Join-Path $Src 'translations') rev-parse HEAD 2>$null | Select-Object -First 1) } catch { }
$ver = (Get-FileHash $PSCommandPath).Hash + '|' + $trHead.Trim()
$sentinel = Join-Path $Src 'translations\source\ru\scp2\source\ooo.po'
$applied = (Test-Path $sentinel) -and ([IO.File]::ReadAllText($sentinel).Contains('Jaz Office'))
if ($applied -and (Test-Path $stamp) -and ([IO.File]::ReadAllText($stamp).Trim() -eq $ver)) { return }

# ---- Правила ----
$map = [ordered]@{ 'Writer' = 'Matin'; 'Calc' = 'Keste'; 'Impress' = 'Korme'; 'Draw' = 'Syzba'; 'Math' = 'Esep'; 'Base' = 'Jinaq' }
$about = @{
    'ru' = [ordered]@{
        'aboutdialog|description' = '%PRODUCTNAME — казахстанский офисный пакет для работы с текстами, таблицами, презентациями и PDF. Открывает и сохраняет файлы Microsoft Office.'
        'aboutdialog|vendor'      = 'Разработчик: %OOOVENDOR.'
        'aboutdialog|copyright'   = '© 2026 Jaz Office. Части программы © 2000–2026 участники сообщества LibreOffice.'
        'aboutdialog|derived'     = '%PRODUCTNAME создан на основе LibreOffice.'
    }
    'kk' = [ordered]@{
        'aboutdialog|description' = '%PRODUCTNAME — мәтіндермен, кестелермен, презентациялармен және PDF-пен жұмыс істеуге арналған қазақстандық кеңсе пакеті. Microsoft Office файлдарын ашады және сақтайды.'
        'aboutdialog|vendor'      = 'Әзірлеуші: %OOOVENDOR.'
        'aboutdialog|copyright'   = '© 2026 Jaz Office. Бағдарлама бөліктері © 2000–2026 LibreOffice қауымдастығының қатысушылары.'
        'aboutdialog|derived'     = '%PRODUCTNAME LibreOffice негізінде жасалған.'
    }
}

$before = '(?<!Corel )(?<!Callisto/)(?<!Option )(?<!OpenOffice\.org 1\.0 )(?<!\.)'
$after  = '(?!\s*\d)(?!\)\s*\d)(?!\.\w)(?! Remote)'
$rules = New-Object System.Collections.Generic.List[object]
$rules.Add(@([regex]"Writer'е", 'Matin'))
foreach ($k in $map.Keys) {
    $rules.Add(@([regex]('(?:%PRODUCTNAME|LibreOffice|\$\[officename\])\s+' + $k + '\b' + $after), ('Jaz ' + $map[$k])))
    $rules.Add(@([regex]($before + '\b' + $k + '\b' + $after), $map[$k]))
}
$quick = [regex]'\b(Writer|Calc|Impress|Draw|Math|Base)\b'
$tagRx = [regex]'(<[^>]*>)'

function Set-Msgstr($L, [string]$ctx, [string]$text) {
    $i = $L.IndexOf('msgctxt "' + $ctx + '"')
    if ($i -lt 0) { return }
    $j = $i + 1
    while ($j -lt $L.Count -and -not $L[$j].StartsWith('msgstr')) { $j++ }
    if ($j -ge $L.Count) { return }
    $k = $j + 1
    while ($k -lt $L.Count -and $L[$k].StartsWith('"')) { $k++ }
    $L.RemoveRange($j, $k - $j)
    $L.Insert($j, 'msgstr "' + $text.Replace('"', '\"') + '"')
}

# ---- 1. Вернуть исходные переводы (убирает наши прошлые замены) ----
$tr = Join-Path $Src 'translations'
$global:LASTEXITCODE = 1
try { & git -C $tr -c core.autocrlf=false checkout -- source/ru source/kk 2>&1 | Out-Null } catch { }
if ($LASTEXITCODE -ne 0) { Write-Host 'Слова Jaz: не удалось вернуть исходные переводы (git) — пропускаю' -ForegroundColor Yellow; return }

# ---- 2. Применить правила ----
$utf8 = New-Object Text.UTF8Encoding $false
$files = 0; $count = 0
foreach ($lang in 'ru', 'kk') {
    $dir = Join-Path $tr "source\$lang"
    if (-not (Test-Path $dir)) { continue }
    foreach ($f in Get-ChildItem $dir -Recurse -Filter *.po) {
        $isHelp = $f.FullName -match '\\helpcontent2\\'
        $isCui = $f.FullName -match '\\cui\\messages\.po$'
        $text = [IO.File]::ReadAllText($f.FullName, $utf8)
        if (-not $isCui -and -not $quick.IsMatch($text)) { continue }
        $lines = $text.Split([char]10)
        $inStr = $false; $n = 0
        for ($i = 0; $i -lt $lines.Length; $i++) {
            $l = $lines[$i]
            if ($l.StartsWith('msgstr')) { $inStr = $true } elseif (-not $l.StartsWith('"')) { $inStr = $false }
            if (-not $inStr -or -not $quick.IsMatch($l)) { continue }
            if ($isHelp) {
                $parts = $tagRx.Split($l)
                for ($p = 0; $p -lt $parts.Length; $p += 2) { foreach ($r in $rules) { $parts[$p] = $r[0].Replace($parts[$p], $r[1]) } }
                $new = [string]::Join('', $parts)
            } else {
                $new = $l
                foreach ($r in $rules) { $new = $r[0].Replace($new, $r[1]) }
            }
            if ($new -ne $l) { $lines[$i] = $new; $n++ }
        }
        if ($isCui) {
            $L = [System.Collections.Generic.List[string]]::new([string[]]$lines)
            foreach ($ctx in $about[$lang].Keys) { Set-Msgstr $L $ctx $about[$lang][$ctx] }
            $lines = $L.ToArray()
        }
        $out = [string]::Join([string][char]10, $lines)
        if ($out -ne $text) {
            [IO.File]::WriteAllText($f.FullName, $out, $utf8)
            $files++; $count += $n
        }
    }
}

# ---- 2б. Переводы новых строк ядра Jaz (правка 0009: название языка «Русский (Казахстан)») ----
$added = @(
    @('ru', 'svtools\messages.po', 'STR_ARR_SVT_LANGUAGE_TABLE', 'Russian (Kazakhstan)', 'Русский (Казахстан)'),
    @('kk', 'svtools\messages.po', 'STR_ARR_SVT_LANGUAGE_TABLE', 'Russian (Kazakhstan)', 'Орыс (Қазақстан)'),
    # правка 0032: у группы функций на вкладке «Формулы» в Keste своя подпись
    @('ru', 'sc\messages.po', 'TabbedCalc|FunctionLibraryLabel', 'Function Library', 'Библиотека функций'),
    @('kk', 'sc\messages.po', 'TabbedCalc|FunctionLibraryLabel', 'Function Library', 'Функциялар кітапханасы'),
    # правка 0033: новая группа «Определённые имена» на вкладке «Формулы» в Keste
    @('ru', 'sc\messages.po', 'TabbedCalc|DefinedNamesLabel', 'Defined Names', 'Определённые имена'),
    @('kk', 'sc\messages.po', 'TabbedCalc|DefinedNamesLabel', 'Defined Names', 'Анықталған атаулар'),
    # правка 0038: выбор языка интерфейса на стартовой странице
    @('ru', 'sfx2\messages.po', 'startcenter|language_label', 'Interface language:', 'Язык интерфейса:'),
    @('kk', 'sfx2\messages.po', 'startcenter|language_label', 'Interface language:', 'Интерфейс тілі:'),
    # правка 0039: отдельные программы Jaz в общем списке «Создать:» стартовой страницы
    @('ru', 'sfx2\messages.po', 'startcenter|open_jazpdf', 'Qujat PDF', 'PDF Qujat'),
    @('kk', 'sfx2\messages.po', 'startcenter|open_jazpdf', 'Qujat PDF', 'PDF Qujat'),
    @('ru', 'sfx2\messages.po', 'startcenter|open_jazjoba', 'Joba Project', 'Проект Joba'),
    @('kk', 'sfx2\messages.po', 'startcenter|open_jazjoba', 'Joba Project', 'Joba жобасы'),
    # правка 0048: Центр Jaz Office — поиск, фильтры по программам и времени, порядок, «Ещё в Jaz Office:»
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_more_label', 'Also in Jaz Office:', 'Ещё в Jaz Office:'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_more_label', 'Also in Jaz Office:', 'Jaz Office-те тағы:'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_title', 'Recent Documents', 'Недавние документы'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_title', 'Recent Documents', 'Соңғы құжаттар'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_search', 'Search by name', 'Поиск по имени'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_search', 'Search by name', 'Аты бойынша іздеу'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_search_tip', 'Show only documents with these letters in the name', 'Показать только документы, в имени которых есть эти буквы'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_search_tip', 'Show only documents with these letters in the name', 'Атауында осы әріптер бар құжаттарды ғана көрсету'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_filter_all', 'All', 'Все'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_filter_all', 'All', 'Барлығы'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_filter_other', 'Other', 'Другие'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_filter_other', 'Other', 'Басқалар'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_filter_all_tip', 'All recent documents', 'Все недавние документы'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_filter_all_tip', 'All recent documents', 'Барлық соңғы құжаттар'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_filter_matin_tip', 'Only Matin documents (texts)', 'Только документы Matin (тексты)'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_filter_matin_tip', 'Only Matin documents (texts)', 'Тек Matin құжаттары (мәтіндер)'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_filter_keste_tip', 'Only Keste documents (spreadsheets)', 'Только таблицы Keste'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_filter_keste_tip', 'Only Keste documents (spreadsheets)', 'Тек Keste кестелері'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_filter_korme_tip', 'Only Korme documents (presentations)', 'Только презентации Korme'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_filter_korme_tip', 'Only Korme documents (presentations)', 'Тек Korme презентациялары'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_filter_other_tip', 'Drawings, databases and other files', 'Рисунки, базы данных и другие файлы'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_filter_other_tip', 'Drawings, databases and other files', 'Суреттер, дерекқорлар және басқа файлдар'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_period_label', 'Changed:', 'Изменён:'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_period_label', 'Changed:', 'Өзгертілген:'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_period_all', 'Any time', 'За всё время'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_period_all', 'Any time', 'Барлық уақыт'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_period_today', 'Today', 'Сегодня'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_period_today', 'Today', 'Бүгін'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_period_week', 'Last 7 days', 'За 7 дней'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_period_week', 'Last 7 days', 'Соңғы 7 күн'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_period_month', 'Last 30 days', 'За 30 дней'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_period_month', 'Last 30 days', 'Соңғы 30 күн'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_period_older', 'Older than a month', 'Больше месяца назад'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_period_older', 'Older than a month', 'Бір айдан бұрын'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_sort_label', 'Order:', 'Порядок:'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_sort_label', 'Order:', 'Реті:'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_sort_recent', 'Recently opened', 'Недавно открытые'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_sort_recent', 'Recently opened', 'Жақында ашылғандар'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_sort_date', 'Date modified', 'По дате изменения'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_sort_date', 'Date modified', 'Өзгертілген күні бойынша'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_sort_name', 'Name', 'По имени'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_sort_name', 'Name', 'Аты бойынша'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_sort_size', 'Size', 'По размеру'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_sort_size', 'Size', 'Өлшемі бойынша'),
    @('ru', 'sfx2\messages.po', 'STR_JAZ_NOTHING_FOUND', 'No documents match the search or the filters.', 'Нет документов по этому поиску или фильтрам.'),
    @('kk', 'sfx2\messages.po', 'STR_JAZ_NOTHING_FOUND', 'No documents match the search or the filters.', 'Бұл іздеу немесе сүзгілер бойынша құжат жоқ.'),
    @('ru', 'sfx2\messages.po', 'STR_JAZ_NOTHING_FOUND_HINT', 'Change the filters or clear the search.', 'Измените фильтры или очистите поиск.'),
    @('kk', 'sfx2\messages.po', 'STR_JAZ_NOTHING_FOUND_HINT', 'Change the filters or clear the search.', 'Сүзгілерді өзгертіңіз немесе іздеуді тазалаңыз.'),
    # Центр v2 (правка 0048): Мои документы, Jaz Server (скоро), правая панель, подписи плиток
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_mydocs', '_My Documents', '_Мои документы'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_mydocs', '_My Documents', '_Менің құжаттарым'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_mydocs_tip', 'Open the Documents folder', 'Открыть папку «Документы»'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_mydocs_tip', 'Open the Documents folder', '«Құжаттар» бумасын ашу'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_server_tip', 'Coming soon: the shared documents of your company on Jaz Server', 'Скоро: общие документы вашей компании на Jaz Server'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_server_tip', 'Coming soon: the shared documents of your company on Jaz Server', 'Жақында: компанияңыздың Jaz Server-дегі ортақ құжаттары'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_filter_server_tip', 'Coming soon: documents on Jaz Server of your company', 'Скоро: документы на Jaz Server вашей компании'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_filter_server_tip', 'Coming soon: documents on Jaz Server of your company', 'Жақында: компанияңыздың Jaz Server-індегі құжаттар'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_server_state', 'Not connected · coming soon', 'Не подключено · скоро'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_server_state', 'Not connected · coming soon', 'Қосылмаған · жақында'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_account', 'Change account…', 'Сменить учётную запись…'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_account', 'Change account…', 'Тіркелгіні ауыстыру…'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_account_tip', 'Coming soon: sign in to Jaz Server of your company and switch between accounts', 'Скоро: вход в Jaz Server вашей компании и переключение между учётными записями'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_account_tip', 'Coming soon: sign in to Jaz Server of your company and switch between accounts', 'Жақында: компанияңыздың Jaz Server-іне кіру және тіркелгілер арасында ауысу'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_server_tile_tip', 'Jaz Server - the cloud of your company: shared folders, access rights, documents in the browser. Coming soon.', 'Jaz Server — облако вашей компании на своём сервере: общие папки, доступ выбранным людям, документы в браузере. Скоро.'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_server_tile_tip', 'Jaz Server - the cloud of your company: shared folders, access rights, documents in the browser. Coming soon.', 'Jaz Server — компанияңыздың өз серверіндегі бұлты: ортақ бумалар, таңдалған адамдарға рұқсат, құжаттар браузерде. Жақында.'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_esep_tile_tip', 'Jaz Esep - accounting. Coming soon.', 'Jaz Esep — бухгалтерия. Скоро.'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_esep_tile_tip', 'Jaz Esep - accounting. Coming soon.', 'Jaz Esep — бухгалтерлік есеп. Жақында.'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_bilim_tile_tip', 'Jaz Bilim - the knowledge base of your company. Coming soon.', 'Jaz Bilim — база знаний вашей компании. Скоро.'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_bilim_tile_tip', 'Jaz Bilim - the knowledge base of your company. Coming soon.', 'Jaz Bilim — компанияңыздың білім қоры. Жақында.'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_today', 'Today', 'Сегодня'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_today', 'Today', 'Бүгін'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_quick_templates', 'Quick templates', 'Быстрые шаблоны'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_quick_templates', 'Quick templates', 'Жылдам үлгілер'),
    @('ru', 'sfx2\messages.po', 'startcenter|jaz_tip', 'Tip of the day', 'Фишка дня'),
    @('kk', 'sfx2\messages.po', 'startcenter|jaz_tip', 'Tip of the day', 'Күннің кеңесі'),
    @('ru', 'sfx2\messages.po', 'STR_JAZ_KIND_MATIN', 'document', 'документ'),
    @('kk', 'sfx2\messages.po', 'STR_JAZ_KIND_MATIN', 'document', 'құжат'),
    @('ru', 'sfx2\messages.po', 'STR_JAZ_KIND_KESTE', 'spreadsheet', 'таблица'),
    @('kk', 'sfx2\messages.po', 'STR_JAZ_KIND_KESTE', 'spreadsheet', 'кесте'),
    @('ru', 'sfx2\messages.po', 'STR_JAZ_KIND_KORME', 'presentation', 'презентация'),
    @('kk', 'sfx2\messages.po', 'STR_JAZ_KIND_KORME', 'presentation', 'презентация'),
    @('ru', 'sfx2\messages.po', 'STR_JAZ_KIND_JOBA', 'projects', 'проекты'),
    @('kk', 'sfx2\messages.po', 'STR_JAZ_KIND_JOBA', 'projects', 'жобалар'),
    @('ru', 'sfx2\messages.po', 'STR_JAZ_SOON', 'coming soon', 'скоро'),
    @('kk', 'sfx2\messages.po', 'STR_JAZ_SOON', 'coming soon', 'жақында')
)
foreach ($e in $added) {
    $f = Join-Path $tr ('source\' + $e[0] + '\' + $e[1])
    if (-not (Test-Path $f)) { continue }
    $text = [IO.File]::ReadAllText($f, $utf8)
    $key = 'msgctxt "' + $e[2] + '"' + [char]10 + 'msgid "' + $e[3] + '"'
    if ($text.Contains($key)) { continue }
    $text = $text.TrimEnd([char]10) + [char]10 + [char]10 + $key + [char]10 + 'msgstr "' + $e[4] + '"' + [char]10
    [IO.File]::WriteAllText($f, $text, $utf8)
    $files++
}

# ---- 2в. Переводы строк установщика по ключу (правки 0010, 0011): у таких строк перевод берётся по ключу,
#          поэтому старый русский/казахский текст надо заменить, иначе остаётся «LibreOffice» ----
$byKey = @(
    @('ru', 'scp2\source\ooo.po', 'STR_FI_TOOLTIP_SOFFICE', 'Jaz Office — казахстанский офисный пакет для текстов, таблиц, презентаций и PDF. Создан на основе LibreOffice.'),
    @('kk', 'scp2\source\ooo.po', 'STR_FI_TOOLTIP_SOFFICE', 'Jaz Office — мәтіндермен, кестелермен, презентациялармен және PDF-пен жұмыс істеуге арналған қазақстандық кеңсе пакеті. LibreOffice негізінде жасалған.'),
    @('ru', 'scp2\source\ooo.po', 'STR_REG_VAL_APPCAPABILITY_DESCRIPTION_OOO', 'Jaz Office'),
    @('kk', 'scp2\source\ooo.po', 'STR_REG_VAL_APPCAPABILITY_DESCRIPTION_OOO', 'Jaz Office'),
    @('ru', 'instsetoo_native\inc_openoffice\windows\msi_languages.po', 'OOO_ARPCONTACTTEMPLATE', 'Jaz Office'),
    @('kk', 'instsetoo_native\inc_openoffice\windows\msi_languages.po', 'OOO_ARPCONTACTTEMPLATE', 'Jaz Office'),
    # правка 0049: окно установщика «Для кого установить Jaz Office» (все пользователи / только я)
    @('ru', 'instsetoo_native\inc_openoffice\windows\msi_languages.po', 'OOO_CONTROL_40', '{&DialogDefaultBold}Для кого установить [ProductName]'),
    @('kk', 'instsetoo_native\inc_openoffice\windows\msi_languages.po', 'OOO_CONTROL_40', '{&DialogDefaultBold}[ProductName] кім үшін орнатылады'),
    @('ru', 'instsetoo_native\inc_openoffice\windows\msi_languages.po', 'OOO_CONTROL_38', 'Выберите, кто будет пользоваться [ProductName] на этом компьютере.'),
    @('kk', 'instsetoo_native\inc_openoffice\windows\msi_languages.po', 'OOO_CONTROL_38', 'Бұл компьютерде [ProductName] бағдарламасын кім пайдаланатынын таңдаңыз.'),
    # правка 0084: окно установщика «Тип файла» — теперь и про PDF (флажок «Документы PDF (Jaz Qujat)» — ниже, 2в+)
    @('ru', 'instsetoo_native\inc_openoffice\windows\msi_languages.po', 'OOO_CONTROL_274', 'Установить [DEFINEDPRODUCT] как приложение по умолчанию для файлов Microsoft Office и PDF.'),
    @('kk', 'instsetoo_native\inc_openoffice\windows\msi_languages.po', 'OOO_CONTROL_274', '[DEFINEDPRODUCT] өнімін Microsoft Office және PDF файлдары үшін негізгі қолданба ретінде орнату.'),
    @('ru', 'instsetoo_native\inc_openoffice\windows\msi_languages.po', 'OOO_CONTROL_275', 'Отмеченные типы файлов будут открываться двойным щелчком в [ProductName], а не в программе, которая открывает их сейчас. Программу для PDF в Windows 10 и 11 меняет только сам человек: если PDF уже открываются в другой программе, Jaz Qujat предложит это при первом запуске.'),
    @('kk', 'instsetoo_native\inc_openoffice\windows\msi_languages.po', 'OOO_CONTROL_275', 'Белгіленген файл түрлері қос шерткенде қазіргі бағдарламада емес, [ProductName] ішінде ашылады. Windows 10 және 11-де PDF бағдарламасын тек адамның өзі ауыстырады: PDF басқа бағдарламада ашылса, Jaz Qujat бірінші іске қосылғанда соны ұсынады.')
)
foreach ($e in $byKey) {
    $f = Join-Path $tr ('source\' + $e[0] + '\' + $e[1])
    if (-not (Test-Path $f)) { continue }
    $L = [System.Collections.Generic.List[string]]::new([string[]]([IO.File]::ReadAllText($f, $utf8).Split([char]10)))
    $i = $L.IndexOf('"' + $e[2] + '\n"')
    if ($i -lt 0) { continue }
    $j = $i + 1
    while ($j -lt $L.Count -and -not $L[$j].StartsWith('msgstr')) { $j++ }
    if ($j -ge $L.Count) { continue }
    $k = $j + 1
    while ($k -lt $L.Count -and $L[$k].StartsWith('"')) { $k++ }
    $L.RemoveRange($j, $k - $j)
    $L.Insert($j, 'msgstr "' + $e[3].Replace('"', '\"') + '"')
    [IO.File]::WriteAllText($f, [string]::Join([string][char]10, $L), $utf8)
    $files++
}

# ---- 2в+. Новые строки установщика (правки 0052, 0084): в переводах LibreOffice их нет — дописываем запись целиком ----
$newKeys = @(
    @('ru', 'CustomAc.ulf', 'OOO_CUSTOMACTION_3', '[ProductName] is running (a window, the Centre or a background process). Save your documents, close all [ProductName] windows and start the setup again.', '[ProductName] сейчас открыт (окно, Центр или работа в фоне). Сохраните документы, закройте все окна [ProductName] и запустите установку ещё раз.'),
    @('kk', 'CustomAc.ulf', 'OOO_CUSTOMACTION_3', '[ProductName] is running (a window, the Centre or a background process). Save your documents, close all [ProductName] windows and start the setup again.', '[ProductName] қазір ашық (терезе, Орталық немесе фондағы жұмыс). Құжаттарды сақтаңыз, [ProductName] барлық терезелерін жабыңыз да, орнатуды қайта іске қосыңыз.'),
    # правка 0084: флажок «Документы PDF (Jaz Qujat)» в окне «Тип файла»
    @('ru', 'Control.ulf', 'OOO_CONTROL_329', '&PDF Documents (Jaz Qujat)', 'Документы &PDF (Jaz Qujat)'),
    @('kk', 'Control.ulf', 'OOO_CONTROL_329', '&PDF Documents (Jaz Qujat)', '&PDF құжаттары (Jaz Qujat)')
)
foreach ($e in $newKeys) {
    $f = Join-Path $tr ('source\' + $e[0] + '\instsetoo_native\inc_openoffice\windows\msi_languages.po')
    if (-not (Test-Path $f)) { continue }
    $text = [IO.File]::ReadAllText($f, $utf8)
    if ($text.Contains('"' + $e[2] + '\n"')) { continue }
    $entry = '#: ' + $e[1] + [char]10 + 'msgctxt ""' + [char]10 + '"' + $e[1] + '\n"' + [char]10 + '"' + $e[2] + '\n"' + [char]10 +
             '"LngText.text"' + [char]10 + 'msgid "' + $e[3].Replace('"', '\"') + '"' + [char]10 + 'msgstr "' + $e[4].Replace('"', '\"') + '"' + [char]10
    $text = $text.TrimEnd([char]10) + [char]10 + [char]10 + $entry
    [IO.File]::WriteAllText($f, $text, $utf8)
    $files++
}

# ---- 2г. Названия на ленте, как в Word и Excel: перевод строки по её ключу (msgctxt) ----
$ribbon = @(
    @('ru', 'sc\messages.po', 'TabbedCalc|FunctionsTabLabel', '~Формулы'),
    @('kk', 'sc\messages.po', 'TabbedCalc|FunctionsTabLabel', '~Формулалар'),
    @('ru', 'sc\messages.po', 'TabbedCalc|labelFunctionsDetective', 'Зависимости формул'),
    @('kk', 'sc\messages.po', 'TabbedCalc|labelFunctionsDetective', 'Формула тәуелділіктері'),
    @('kk', 'sc\messages.po', 'TabbedCalc|labelFunctionsGoalSeeker', 'Параметрді іріктеу'),
    # Стартовая страница, «Создать:» — названия в именительном падеже, как подписи кнопок
    # (в переводе LibreOffice — винительный: «Таблицу», «Презентацию», «Базу данных»)
    @('ru', 'sfx2\messages.po', 'startcenter|writer_all', '_Документ Matin'),
    @('ru', 'sfx2\messages.po', 'startcenter|calc_all', '_Таблица Keste'),
    @('ru', 'sfx2\messages.po', 'startcenter|impress_all', '_Презентация Korme'),
    @('ru', 'sfx2\messages.po', 'startcenter|draw_all', '_Рисунок Syzba'),
    @('ru', 'sfx2\messages.po', 'startcenter|math_all', '_Формула Esep'),
    @('ru', 'sfx2\messages.po', 'startcenter|database_all', '_База данных Jinaq')
)
foreach ($e in $ribbon) {
    $f = Join-Path $tr ('source\' + $e[0] + '\' + $e[1])
    if (-not (Test-Path $f)) { continue }
    $L = [System.Collections.Generic.List[string]]::new([string[]]([IO.File]::ReadAllText($f, $utf8).Split([char]10)))
    Set-Msgstr $L $e[2] $e[3]
    [IO.File]::WriteAllText($f, [string]::Join([string][char]10, $L), $utf8)
    $files++
}

# ---- 2д. Имена функций Keste как в русском Excel (support.microsoft.com, «Функции ссылки и поиска»):
#          TAKE — ВЗЯТЬ, DROP — СБРОСИТЬ, TOCOL — ПОСТОЛБЦ, TOROW — ПОСТРОК (в LibreOffice: ВКЛ, ИСКЛ, ВСТОЛБЦ, ВСТРОКУ).
#          В файлах формулы хранятся с английскими именами, поэтому старые таблицы не меняются ----
$fnames = @(
    @('TAKE', 'ВЗЯТЬ'), @('DROP', 'СБРОСИТЬ'), @('TOCOL', 'ПОСТОЛБЦ'), @('TOROW', 'ПОСТРОК')
)
$f = Join-Path $tr 'source\ru\formula\messages.po'
if (Test-Path $f) {
    $L = [System.Collections.Generic.List[string]]::new([string[]]([IO.File]::ReadAllText($f, $utf8).Split([char]10)))
    foreach ($e in $fnames) {
        for ($i = 0; $i -lt $L.Count - 2; $i++) {
            if ($L[$i] -eq 'msgctxt "RID_STRLIST_FUNCTION_NAMES"' -and $L[$i + 1] -eq ('msgid "' + $e[0] + '"') -and $L[$i + 2].StartsWith('msgstr')) {
                $L[$i + 2] = 'msgstr "' + $e[1] + '"'
                break
            }
        }
    }
    [IO.File]::WriteAllText($f, [string]::Join([string][char]10, $L), $utf8)
    $files++
}

# ---- 3. Сборка LibreOffice не замечает изменённых переводов: удаляем готовые .mo, чтобы она собрала их заново ----
Get-ChildItem (Join-Path $Src 'workdir\MoTarget') -Filter *.mo -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
# 17.12.2026: окна установщика (Control.ulf и др.) тоже собираются из переводов, но сборка их не пересобирает при
# смене переводов (с 09.12 в окне было «Данные пользователя» вместо «Для кого установить Jaz Office») — удаляем,
# чтобы собрались заново
Get-ChildItem (Join-Path $Src 'workdir\CustomTarget\instsetoo_native\install\win_ulffiles') -Filter *.ulf -ErrorAction SilentlyContinue |
    Remove-Item -Force -ErrorAction SilentlyContinue
[IO.File]::WriteAllText($stamp, $ver)
Write-Host "Слова Jaz в интерфейсе: имена модулей — строк $count, файлов $files; тексты «О программе» обновлены" -ForegroundColor Green
