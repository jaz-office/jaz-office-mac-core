# Jaz Office — вкладки ленты называются, как в Microsoft Office (отзыв 01.12.2026: «разница большая с Вордом, Excel — прям режет»)
# Русский: «Главное» → «Главная», «Проверка» → «Рецензирование», «Разметка» → «Макет» (в Keste — «Разметка страницы»),
#          «Рисунок» → «Рисование», «Расширение» → «Надстройки», в Korme «Дизайн» → «Конструктор», «Демонстрация» → «Слайд-шоу».
# Казахский: «Үй бумасы» / «Үй» → «Басты», «Тексеру» → «Рецензиялау», «Жайма» → «Макет» (в Keste — «Бет макеті»),
#          «Draw» (не было перевода) → «Сурет салу», «Кеңейту» → «Қондырмалар». Matin, Keste, Korme, Syzba.
# Основной стиль абзаца (Matin) и ячейки (Keste): «Базовый» → «Обычный», по-казахски — «Қалыпты», как в Word и Excel.
# Меняет только эти переводы (msgstr по ключу msgctxt) в <диск>:\jaz\core\translations\source\ru и \kk, файл пишет, только
# если в нём что-то поменялось, и тогда удаляет готовые .mo этой программы, чтобы сборка собрала их заново.
# Вызывается из build.ps1 после jaz-names.ps1 при каждой сборке (jaz-names.ps1, когда меняется, возвращает исходные
# переводы — этот файл тогда просто применяет правила снова).
param([Parameter(Mandatory = $true)][string]$Src)

$tr = Join-Path $Src 'translations'
$utf8 = New-Object Text.UTF8Encoding $false
$rules = @(
    # Matin
    @('ru', 'sw', 'TabbedWriter|HomeTabLabel', '~Главная'),
    @('ru', 'sw', 'TabbedWriter|LayoutTabLabel', '~Макет'),
    @('ru', 'sw', 'TabbedWriter|ReviewTabLabel', '~Рецензирование'),
    @('ru', 'sw', 'TabbedWriter|ExtensionLabel', 'Над~стройки'),
    @('ru', 'sw', 'TabbedWriter|ExtensionMenuButton', 'Над_стройки'),
    @('ru', 'sw', 'TabbedWriter|DrawTabLabel', '~Рисование'),
    @('kk', 'sw', 'TabbedWriter|HomeTabLabel', '~Басты'),
    @('kk', 'sw', 'TabbedWriter|LayoutTabLabel', '~Макет'),
    @('kk', 'sw', 'TabbedWriter|ReviewTabLabel', '~Рецензиялау'),
    @('kk', 'sw', 'TabbedWriter|ExtensionLabel', '~Қондырмалар'),
    @('kk', 'sw', 'TabbedWriter|ExtensionMenuButton', '_Қондырмалар'),
    @('kk', 'sw', 'TabbedWriter|DrawTabLabel', '~Сурет салу'),
    # Keste
    @('ru', 'sc', 'TabbedCalc|HomeTabLabel', '~Главная'),
    @('ru', 'sc', 'TabbedCalc|LayoutTabLabel', '~Разметка страницы'),
    @('ru', 'sc', 'TabbedCalc|ReviewTabLabel', '~Рецензирование'),
    @('ru', 'sc', 'TabbedCalc|ExtensionTabLabel', 'Над~стройки'),
    @('ru', 'sc', 'TabbedCalc|ExtensionMenuButton', 'Над_стройки'),
    @('ru', 'sc', 'TabbedCalc|DrawTabLabel', '~Рисование'),
    @('kk', 'sc', 'TabbedCalc|HomeTabLabel', '~Басты'),
    @('kk', 'sc', 'TabbedCalc|LayoutTabLabel', '~Бет макеті'),
    @('kk', 'sc', 'TabbedCalc|ReviewTabLabel', '~Рецензиялау'),
    @('kk', 'sc', 'TabbedCalc|ExtensionTabLabel', '~Қондырмалар'),
    @('kk', 'sc', 'TabbedCalc|ExtensionMenuButton', '_Қондырмалар'),
    @('kk', 'sc', 'TabbedCalc|DrawTabLabel', '~Сурет салу'),
    # Korme
    @('ru', 'sd', 'TabbedImpress|HomeTabLabel', '~Главная'),
    @('ru', 'sd', 'TabbedImpress|LayoutTabLabel', '~Макет'),
    @('ru', 'sd', 'TabbedImpress|DesignTabLabel', '~Конструктор'),
    @('ru', 'sd', 'TabbedImpress|SlideTabLabel', '~Слайд-шоу'),
    @('ru', 'sd', 'TabbedImpress|DrawTabLabel', '~Рисование'),
    @('ru', 'sd', 'TabbedImpress|ReviewTabLabel', '~Рецензирование'),
    @('ru', 'sd', 'TabbedImpress|ExtensionTabLabel', 'Над~стройки'),
    @('ru', 'sd', 'TabbedImpress|ExtensionMenuButton', 'Над_стройки'),
    @('kk', 'sd', 'TabbedImpress|HomeTabLabel', '~Басты'),
    @('kk', 'sd', 'TabbedImpress|LayoutTabLabel', '~Макет'),
    @('kk', 'sd', 'TabbedImpress|ReviewTabLabel', '~Рецензиялау'),
    @('kk', 'sd', 'TabbedImpress|ExtensionTabLabel', '~Қондырмалар'),
    @('kk', 'sd', 'TabbedImpress|ExtensionMenuButton', '_Қондырмалар'),
    @('kk', 'sd', 'TabbedImpress|DrawTabLabel', '~Сурет салу'),
    # Syzba
    @('ru', 'sd', 'TabbedDraw|HomeTabLabel', '~Главная'),
    @('ru', 'sd', 'TabbedDraw|LayoutTabLabel', '~Макет'),
    @('ru', 'sd', 'TabbedDraw|DrawTabLabel', '~Рисование'),
    @('ru', 'sd', 'TabbedDraw|ReviewTabLabel', '~Рецензирование'),
    @('ru', 'sd', 'TabbedDraw|ExtensionTabLabel', 'Над~стройки'),
    @('ru', 'sd', 'TabbedDraw|ExtensionMenuButton', 'Над_стройки'),
    @('kk', 'sd', 'TabbedDraw|HomeTabLabel', '~Басты'),
    @('kk', 'sd', 'TabbedDraw|LayoutTabLabel', '~Макет'),
    @('kk', 'sd', 'TabbedDraw|ReviewTabLabel', '~Рецензиялау'),
    @('kk', 'sd', 'TabbedDraw|ExtensionTabLabel', '~Қондырмалар'),
    @('kk', 'sd', 'TabbedDraw|ExtensionMenuButton', '_Қондырмалар'),
    # Основной стиль абзаца и ячейки — «Обычный», как в Word и Excel (было «Базовый»; «Тестирование» №9)
    @('ru', 'sw', 'STR_POOLCOLL_STANDARD', 'Обычный'),
    @('kk', 'sw', 'STR_POOLCOLL_STANDARD', 'Қалыпты'),
    @('ru', 'sc', 'STR_STYLENAME_STANDARD', 'Обычный'),
    @('kk', 'sc', 'STR_STYLENAME_STANDARD', 'Қалыпты'),
    # 15.12.2026 (песочница 2026.12.15.1): группы вкладки «Функции» Keste были по-английски — в переводах LibreOffice
    # этих строк нет, поэтому пятым полем — английский текст: строки нет — она добавляется в конец messages.po
    @('ru', 'sc', 'TabbedCalc|FunctionLibraryLabel', 'Библиотека функций', 'Function Library'),
    @('ru', 'sc', 'TabbedCalc|DefinedNamesLabel', 'Определенные имена', 'Defined Names'),
    @('kk', 'sc', 'TabbedCalc|FunctionLibraryLabel', 'Функциялар кітапханасы', 'Function Library'),
    @('kk', 'sc', 'TabbedCalc|DefinedNamesLabel', 'Анықталған атаулар', 'Defined Names')
)

# msgstr по ключу: $true, если строка поменялась
function Set-Msgstr($L, [string]$ctx, [string]$text, [string]$msgid = '') {
    $i = $L.IndexOf('msgctxt "' + $ctx + '"')
    if ($i -lt 0) {
        # 15.12.2026: строки нет в переводах (новая строка Jaz или LibreOffice) — добавить, если знаем английский текст
        if (-not $msgid) { return $false }
        $L.Add('')
        $L.Add('#. jaz-names-office')
        $L.Add('msgctxt "' + $ctx + '"')
        $L.Add('msgid "' + $msgid.Replace('"', '\"') + '"')
        $L.Add('msgstr "' + $text.Replace('"', '\"') + '"')
        return $true
    }
    $j = $i + 1
    while ($j -lt $L.Count -and -not $L[$j].StartsWith('msgstr')) { $j++ }
    if ($j -ge $L.Count) { return $false }
    $k = $j + 1
    while ($k -lt $L.Count -and $L[$k].StartsWith('"')) { $k++ }
    $new = 'msgstr "' + $text.Replace('"', '\"') + '"'
    if ($k - $j -eq 1 -and $L[$j] -eq $new) { return $false }
    $L.RemoveRange($j, $k - $j)
    $L.Insert($j, $new)
    return $true
}

$changed = 0
foreach ($g in ($rules | Group-Object { $_[0] + '|' + $_[1] })) {
    $lang, $mod = $g.Group[0][0], $g.Group[0][1]
    $f = Join-Path $tr ('source\' + $lang + '\' + $mod + '\messages.po')
    if (-not (Test-Path $f)) { continue }
    $L = [System.Collections.Generic.List[string]]::new([string[]]([IO.File]::ReadAllText($f, $utf8).Split([char]10)))
    $n = 0
    foreach ($e in $g.Group) { if (Set-Msgstr $L $e[2] $e[3] $(if ($e.Count -gt 4) { $e[4] } else { '' })) { $n++ } }
    if ($n -eq 0) { continue }
    [IO.File]::WriteAllText($f, [string]::Join([string][char]10, $L), $utf8)
    # сборка не замечает изменённых переводов — удаляем готовые .mo этой программы и языка
    Get-ChildItem (Join-Path $Src 'workdir\MoTarget') -Filter ($mod + $lang + '*.mo') -ErrorAction SilentlyContinue |
        Remove-Item -Force -ErrorAction SilentlyContinue
    $changed += $n
}
if ($changed) { Write-Host "Вкладки ленты как в Microsoft Office: строк переводов — $changed" -ForegroundColor Green }
