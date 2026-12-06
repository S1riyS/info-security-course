#set document(title: "ЛР4 Монтирование томов и ссылки NTFS")
#set page(paper: "a4", margin: (top: 2cm, bottom: 2cm, left: 2cm, right: 2cm))

#set text(lang: "ru", font: ("Liberation Serif", "Times New Roman"), size: 14pt)
#set par(justify: true, leading: 0.8em, first-line-indent: 1.25cm)
#set heading(numbering: "1.")
#show heading: set par(first-line-indent: 0pt)

#show raw: set text(font: ("Liberation Mono", "Consolas"), size: 11pt)

// Титульный лист

#align(center)[
  #set par(first-line-indent: 0pt)
  #text(size: 12pt)[
    Федеральное государственное автономное образовательное учреждение\
    высшего образования\
    *«Национальный исследовательский университет ИТМО»*
  ]

  #v(0.4cm)
  #text(size: 12pt)[Факультет программной инженерии и компьютерной техники]

  #v(3.5cm)

  #text(size: 16pt, weight: "bold")[
    Лабораторная работа №4\
    «Монтирование томов и ссылки NTFS»
  ]

  #v(0.6cm)
  #text(size: 13pt)[по дисциплине «Информационная безопасность»]

  #v(5cm)

  #align(right)[
    #set par(first-line-indent: 0pt)
    #grid(
      columns: 10cm,
      row-gutter: 0.5em,
      align: (right, left),
      [*Студенты:*],
      [Анкудинов Кирилл Константинович],
      [Кортыш Константин Олегович],
      [Соколов Артём Олегович],
      [*Группа:*],
      [P3418],
      [*Преподаватель:*],
      [Оголюк Александр Александрович],
    )
  ]

  #v(1fr)
  #text(size: 12pt)[Санкт-Петербург, 2026]
]

#pagebreak()

#set page(numbering: "1")
#counter(page).update(1)

#outline(title: "Содержание")

#pagebreak()

= Ход работы

== Справка mountvol

```bash
mountvol
```

#figure(
  image("images/1_mountvol.png", width: 100%),
  caption: [Справка `mountvol` и текущие точки подключения],
)

Том задаётся именем `\\?\Volume{GUID}\`. Буква и папка только ссылаются на это имя.

- `path` -- каталог NTFS, в котором создаётся точка подключения.
- `VolumeName` -- имя тома `\\?\Volume{GUID}\`.
- `/L` -- показать имя тома, подключённого к пути.
- `/D` -- снять точку подключения.

== Подопытный том

Подопытный том -- виртуальный диск с буквой `E:`, точка подключения -- `D:\TEMP_E`. Права меняет администратор, доступ проверяет учётная запись `stud`.

```bash
diskpart
create vdisk file="D:\lab4\vol.vhdx" maximum=64 type=expandable
select vdisk file="D:\lab4\vol.vhdx"
attach vdisk
create partition primary
format fs=ntfs quick label=LAB4
assign letter=E
exit
fsutil fsinfo volumeinfo E:
fsutil fsinfo drives
```

#figure(
  image("images/2_diskpart.png", width: 100%),
  caption: [Создание виртуального диска и буква `E:`],
)

#figure(
  image("images/3_volume.png", width: 100%),
  caption: [Параметры тома `E:` и список букв],
)

Файл `D:\lab4\vol.vhdx` -- динамический VHD до 64 МБ, NTFS, метка `LAB4`, серийный номер `0xfe184d8f`. Для дальнейших проверок у тома есть три нужных свойства:

- списки доступа;
- точки повторной обработки;
- жёсткие ссылки.

== Точка подключения

```bash
echo readme> E:\readme.txt
mkdir D:\TEMP_E
mountvol E: /L
mountvol D:\TEMP_E \\?\Volume{49515b4f-0000-0000-0000-010000000000}\
dir E:\
dir D:\TEMP_E
dir /AL D:\
```

#figure(
  image("images/4_mountpoint.png", width: 100%),
  caption: [Точка `D:\TEMP_E` на томе `E:`],
)

- `mountvol E: /L` вернул `\\?\Volume{49515b4f-0000-0000-0000-010000000000}\`.
- `dir E:\` и `dir D:\TEMP_E` показывают один и тот же `readme.txt`.
- `dir /AL D:\` помечает каталог как `<JUNCTION>` с тем же именем тома.

== Права на папку и на диск

У папки `D:\TEMP_E` и у диска `E:` разные списки для `stud`. Наследование отключено. Группы Users, Everyone и Authenticated Users сняты, администраторы и система оставлены с полным доступом.

Буквы наборов:

- `R` -- чтение данных, атрибутов и разрешений;
- `W` -- создание файлов и папок, запись атрибутов;
- `X` -- обход папки;
- `P` -- смена разрешений;
- `O` -- смена владельца.

Delete и Delete subfolders and files не входят ни в один набор. У папки область действия -- This folder only, у диска -- This folder, subfolders and files.

=== Папка RX, диск RWPO

#figure(
  image("images/5_folder_rx.png", width: 88%),
  caption: [RX для `stud` на `D:\TEMP_E`],
)

#figure(
  image("images/6_folder_acl.png", width: 88%),
  caption: [Список доступа `D:\TEMP_E`],
)

#figure(
  image("images/7_disk_rwpo.png", width: 88%),
  caption: [RWPO для `stud` на `E:`],
)

#figure(
  image("images/8_disk_acl.png", width: 88%),
  caption: [Список доступа `E:`],
)

```bash
dir E:\
dir D:\TEMP_E
type E:\readme.txt
type D:\TEMP_E\readme.txt
echo from_disk> E:\from_disk.txt
echo from_folder> D:\TEMP_E\from_folder.txt
```

#figure(
  image("images/9_stud_rwpo.png", width: 100%),
  caption: [Проверка от `stud`: папка RX, диск RWPO],
)

`dir`, `type` и `echo` проходят по обоим путям.

=== Папка RWPO, диск RX

#figure(
  image("images/10_folder_rwpo.png", width: 88%),
  caption: [RWPO для `stud` на `D:\TEMP_E`],
)

#figure(
  image("images/11_disk_rx.png", width: 88%),
  caption: [RX для `stud` на `E:`],
)

Перед повтором тех же шести команд удалены `from_disk.txt` и `from_folder.txt`.

#figure(
  image("images/12_stud_rx.png", width: 100%),
  caption: [Проверка от `stud`: папка RWPO, диск RX],
)

#figure(
  {
    set text(size: 12pt)
    table(
      columns: (1.5fr, 1.2fr, 1fr, 1fr, 1.6fr),
      align: (left, left, left, left, left),
      table.header([*Комбинация*], [*Путь*], [*dir*], [*type*], [*echo*]),
      [Папка RX, диск RWPO], [`E:\`], [есть список], [`readme`], [файл создан],
      [Папка RX, диск RWPO], [`D:\TEMP_E`], [тот же список], [`readme`], [файл создан],
      [Папка RWPO, диск RX], [`E:\`], [есть список], [`readme`], [`Access is denied.`],
      [Папка RWPO, диск RX], [`D:\TEMP_E`], [тот же список], [`readme`], [`Access is denied.`],
    )
  },
  caption: [Доступ `stud` по букве и по точке подключения],
)

Оба пути ведут в один том, поэтому результаты совпадают. Создание файла проверяется по корню `E:`, а не по папке `D:\TEMP_E`: при RWPO на диске запись есть, при RX на диске оба `echo` получают отказ.

== Окружение второй части

Вторая половина работы выполнена на другом компьютере -- `jarvis-one-6`, права меняет администратор `dingovina`. Окружение собрано заново: виртуальный диск и учётная запись `stud`. Точка подключения `D:\TEMP_E` не создавалась -- для ссылок она не нужна.

```bash
whoami
hostname
fsutil fsinfo drives
net user stud /add *
net user
```

#figure(
  image("images/13_env.png", width: 100%),
  caption: [Машина `Jarvis-One-6` и учётная запись `stud`],
)

Физический диск на машине один -- `C:\`. Учётная запись `stud` уже существовала: `net user stud /add *` вернул «Учетная запись уже существует», доступ проверяется от существующей записи.

Виртуальный диск пересоздан теми же командами `diskpart`, что в разделе «Подопытный том»: файл `C:\lab4\vol.vhdx`, буква `E:`.

#figure(
  image("images/14_disk.png", width: 100%),
  caption: [Параметры пересозданного тома `E:`],
)

Том снова NTFS с меткой `LAB4`; серийный номер `0xa06f5134` отличается от первой части -- диск пересоздан.

== Ссылки

Те же проверки разграничения доступа, но для ссылок на файловые объекты. Ссылки создаёт администратор в `cmd`: `mklink /H` -- жёсткую, `mklink` -- символическую на файл, `mklink /D` -- символическую на каталог.

=== Создание ссылок

```bash
mkdir E:\links
echo target> E:\links\file.txt
mkdir E:\links\dir
echo inside> E:\links\dir\inside.txt
mklink /H E:\links\file_hard.txt E:\links\file.txt
mklink E:\links\file_sym.txt E:\links\file.txt
mklink /D E:\links\dir_sym E:\links\dir
dir E:\links
```

#figure(
  image("images/15_links.png", width: 100%),
  caption: [Создание ссылок и список `E:\links`],
)

`dir` помечает `file_sym.txt` как `<SYMLINK>`, а `dir_sym` как `<SYMLINKD>`, у обеих в скобках стоит цель. `file_hard.txt` лежит в списке как обычный файл того же размера, что `file.txt`, -- 8 байт: жёсткая ссылка от обычного имени не отличается.

Каталог жёсткой ссылкой не создаётся:

```bash
mklink /H E:\links\dir_hard E:\links\dir
```

`mklink /H` на каталог отвечает «Отказано в доступе»: жёсткие ссылки существуют только для файлов.

=== Жёсткая ссылка

У жёсткой ссылки нет собственного списка доступа: `file.txt` и `file_hard.txt` -- один файл с двумя именами. Набор RX для `stud` ставился один раз, через имя `file.txt`; окно второго имени показывает тот же список без изменений.

#figure(
  image("images/16_file_rx.png", width: 88%),
  caption: [RX для `stud` на `file.txt`],
)

#figure(
  image("images/17_file_hard_rx.png", width: 88%),
  caption: [Тот же список через второе имя `file_hard.txt`],
)

Проверка от `stud`:

```bash
type E:\links\file.txt
type E:\links\file_hard.txt
echo hard> E:\links\file_hard.txt
```

#figure(
  image("images/18_stud_hard.png", width: 100%),
  caption: [Чтение по обоим именам, запись запрещена],
)

`type` печатает `target` по обоим именам. `echo` получает «Отказано в доступе»: у файла одна запись `stud` с набором RX, и права W в ней нет -- имя, через которое идёт запись, роли не играет.

=== Символическая ссылка на файл

Здесь у двух имён разные списки. У цели `file.txt` остаётся RX из раздела «Жёсткая ссылка», а ссылке `file_sym.txt` ставится собственный набор `stud` -- RWPO.

#figure(
  image("images/19_sym_target_rx.png", width: 88%),
  caption: [RX для `stud` на цели `file.txt`],
)

#figure(
  image("images/20_sym_link_rwpo.png", width: 88%),
  caption: [RWPO для `stud` на ссылке `file_sym.txt`],
)

Проверка от `stud`:

```bash
type E:\links\file.txt
type E:\links\file_sym.txt
echo sym> E:\links\file_sym.txt
```

#figure(
  image("images/21_stud_sym.png", width: 100%),
  caption: [Чтение через ссылку проходит, запись запрещена],
)

`type` печатает `target` и по цели, и по ссылке. `echo` через ссылку получает «Отказано в доступе», хотя у самой ссылки запись разрешена (RWPO): при открытии по имени ссылки Windows переходит к цели, и права запрашиваемой операции проверяются по цели -- у цели только RX, записи нет. Собственный набор ссылки на результат не повлиял.

=== Символическая ссылка на каталог

У каталога `dir` -- `stud` RX с областью «Эта папка, её подпапки и файлы» и заменой прав у вложенных, поэтому `inside.txt` получил те же RX. У ссылки `dir_sym` -- собственный набор `stud` RWPO.

#figure(
  image("images/22_dir_rx.png", width: 88%),
  caption: [RX для `stud` на каталоге `dir`],
)

#figure(
  image("images/23_dirsym_rwpo.png", width: 88%),
  caption: [RWPO для `stud` на ссылке `dir_sym`],
)

Проверка от `stud`:

```bash
dir E:\links\dir
dir E:\links\dir_sym
type E:\links\dir\inside.txt
type E:\links\dir_sym\inside.txt
```

#figure(
  image("images/24_stud_dirsym.png", width: 100%),
  caption: [`dir` и `type` по обоим путям],
)

Оба `dir` показывают один и тот же `inside.txt`, оба `type` печатают `inside`, отказов нет: содержимое через ссылку открывается по правам цели -- RX на `dir` разрешает и просмотр, и чтение. Собственная маска ссылки (RWPO, без Traverse folder / execute file) проход через неё не ограничила.

#figure(
  {
    set text(size: 12pt)
    table(
      columns: (1.2fr, 1.1fr, 1.1fr, 1fr, 1fr, 1.3fr),
      align: (left, left, left, left, left, left),
      table.header([*Объект*], [*Права цели*], [*Права второго имени*], [*Чтение по цели*], [*Чтение по ссылке*], [*Запись*]),
      [`file_hard.txt`], [RX, список общий], [тот же список], [`target`], [`target`], [`Отказано в доступе.`],
      [`file_sym.txt`], [RX], [RWPO], [`target`], [`target`], [`Отказано в доступе.`],
      [`dir_sym`], [RX], [RWPO], [`dir` показывает `inside.txt`], [тот же список], [-- не проверялась],
    )
  },
  caption: [Доступ `stud` по прямым именам и через ссылки],
)

== Запуск исполняемых файлов

Дополнительный эксперимент: как набор прав влияет на запуск программы. Подопытный файл -- копия `whoami.exe`: она печатает имя пользователя, и по выводу видно, что запуск удался. Проверяются те же три имени: прямое, жёсткая ссылка и символическая.

```bash
copy %SystemRoot%\System32\whoami.exe E:\links\app.exe
mklink /H E:\links\app_hard.exe E:\links\app.exe
mklink E:\links\app_sym.exe E:\links\app.exe
```

=== Цель RX, ссылка RWPO

У цели `app.exe` -- `stud` набор RX. У символической ссылки `app_sym.exe` -- собственный набор `stud` RWPO, без Traverse folder / execute file.

#figure(
  image("images/25_app_rx.png", width: 88%),
  caption: [RX для `stud` на `app.exe`],
)

#figure(
  image("images/26_app_sym_rwpo.png", width: 88%),
  caption: [RWPO для `stud` на ссылке `app_sym.exe`],
)

Запуск от `stud`:

```bash
E:\links\app.exe
E:\links\app_hard.exe
E:\links\app_sym.exe
```

#figure(
  image("images/27_stud_exec_a.png", width: 100%),
  caption: [Программа запускается по всем трём именам],
)

Все три запуска печатают `jarvis-one-6\stud`. У ссылки право X не выдано, но запуск через неё прошёл: при открытии по имени ссылки Windows переходит к цели, и право на исполнение проверяется по цели -- у цели X есть.

=== Цель R, ссылка с X

Теперь галочка X переезжает: у цели `app.exe` она снимается (остаётся набор R), а ссылке `app_sym.exe` добавляется -- в маске ссылки появляется право на исполнение.

#figure(
  image("images/28_app_r.png", width: 88%),
  caption: [R для `stud` на `app.exe`: X снят],
)

#figure(
  image("images/29_app_sym_rwxpo.png", width: 88%),
  caption: [В маске ссылки `app_sym.exe` появился X],
)

Те же три запуска от `stud`:

```bash
E:\links\app.exe
E:\links\app_hard.exe
E:\links\app_sym.exe
```

#figure(
  image("images/30_stud_exec_b.png", width: 100%),
  caption: [Все три запуска запрещены],
)

Все три имени отвечают «Отказано в доступе». Для запуска программе нужны R и X одновременно, и проверяются они по цели: X с цели снят, и даже наличие X в маске символической ссылки не помогает. Результат повторяет вывод раздела о символической ссылке на файл, но уже для другой операции -- исполнения.

#figure(
  {
    set text(size: 12pt)
    table(
      columns: (1.3fr, 0.9fr, 1fr, 1.1fr, 1.1fr, 1.1fr),
      align: (left, left, left, left, left, left),
      table.header([*Этап*], [*Права цели*], [*Права ссылки*], [*`app.exe`*], [*`app_hard.exe`*], [*`app_sym.exe`*]),
      [Цель RX, ссылка RWPO], [RX], [RWPO, без X], [запущен], [запущен], [запущен],
      [Цель R, ссылка с X], [R], [RWXPO], [`Отказано в доступе.`], [`Отказано в доступе.`], [`Отказано в доступе.`],
    )
  },
  caption: [Запуск `app.exe` от `stud` при разных масках],
)

= Выводы

+ У тома есть постоянное имя `\\?\Volume{GUID}\`. Буква `E:` и папка `D:\TEMP_E` только указывают на него, поэтому `dir` по обоим путям показывает один и тот же `readme.txt`. В `dir /AL` папка помечена как `<JUNCTION>`: это точка подключения, а не отдельный диск.
+ Том `E:` создан в NTFS (серийный номер `0xfe184d8f`). На нём можно ставить разные права, подключать том к папке и создавать жёсткие ссылки. Эти три возможности нужны для обеих частей работы.
+ Новый файл создаётся по правам диска `E:`, а не по правам папки `D:\TEMP_E`. Пока на диске был набор RWPO, запись проходила и через букву, и через папку. Когда на диске оставили только RX, оба `echo` вернули `Access is denied.`, хотя на папке запись была разрешена.
+ Жёсткая ссылка -- второе имя того же файла. Собственного списка доступа у неё нет: окна свойств обоих имён показывают одну запись `stud`, поэтому `type` печатает `target` по обоим именам, а `echo` получает «Отказано в доступе» через любое из них. Каталог жёсткой ссылкой связать нельзя: `mklink /H` на каталог отвечает «Отказано в доступе».
+ У символической ссылки список доступа свой, но на проверку прав он не влияет. На `file_sym.txt` и `dir_sym` у `stud` стоял RWPO, на целях -- RX. Чтение через ссылки прошло, а `echo` через `file_sym.txt` получил «Отказано в доступе»: при открытии по имени ссылки Windows переходит к цели и проверяет права запрашиваемой операции по цели. Собственная маска ссылки не участвует -- даже отсутствие Traverse folder / execute file на `dir_sym` не помешало пройти по ссылке в каталог.
+ Право на запуск программы проверяется так же -- по цели, и для запуска нужны R и X одновременно. Копия `whoami.exe` с набором RX запускалась по всем трём именам, включая ссылку без X в собственной маске. Когда у цели сняли X, отказали все три имени -- даже у ссылки, в маске которой X появился.
