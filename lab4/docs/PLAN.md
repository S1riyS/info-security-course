# План выполнения ЛР №4

Задание — в [TASK.md](TASK.md). На слайде утилита названа `makelink`, в командной строке это `mklink`.

Разделы 1–2 выполнены на одной машине. Подопытный диск — виртуальный том `D:\lab4\vol.vhdx` с буквой `E:`, как в задании. Папка точки подключения — `D:\TEMP_E`. Дальше в разделах 1–2 `E:` означает этот диск.

Окна `cmd` уже открыты: `ADMIN` (повышенное, пользователь `kiril`) и `STUD` (`stud`). Команды из разделов ниже — в том окне, которое названо. Права ставятся мышью в Проводнике: на защите это видно по галочкам. Система на английском, подписи кнопок ниже английские.

Снимки класть в `lab4/report/images/`. Где стоит «В отчёт», в отчёт идёт команда и ответ. Где стоит `📸`, кадр снимать сразу, не закрывая окно.

## Уже сделано

Повторять не нужно. Это уже есть в отчёте.

- `whoami` в обоих окнах: `desktop-bcv3lvn\kiril` и `desktop-bcv3lvn\stud`.
- `mountvol` без параметров: справка и список томов.
- Виртуальный диск `D:\lab4\vol.vhdx`, NTFS, метка `LAB4`, буква `E:`.

## 1. Точка подключения

Окно ADMIN.

Файл, по которому потом проверяется чтение:

```bat
echo readme> E:\readme.txt
mkdir D:\TEMP_E
mountvol E: /L
```

`mountvol E: /L` печатает имя тома, строку вида `\\?\Volume{........}\`. Скопировать её целиком, вместе с `\` в конце, и подставить в следующую команду. Папка `D:\TEMP_E` на этот момент пустая.

```bat
mountvol D:\TEMP_E \\?\Volume{вставить}\
dir E:\
dir D:\TEMP_E
dir /AL D:\
```

Оба `dir` показывают `readme.txt`. В `dir /AL D:\` папка `TEMP_E` видна как точка подключения, в скобках то же имя тома.

В отчёт: команда `mountvol` с именем тома и оба `dir`.
📸 take screenshot — окно ADMIN с `dir /AL D:\` и обоими `dir`, пока оно открыто.

## 2. Права на папку и на диск

Два разных списка: у папки `D:\TEMP_E` свой, у диска `E:` свой. Это два разных окна свойств.

- Папка: правый щелчок по `D:\TEMP_E` → Properties → Security → Advanced.
- Диск: This PC → диск `E:` → Properties → Security → Advanced.

В каждом окне одно и то же.

1. Disable inheritance → Convert inherited permissions into explicit permissions on this object.
2. Удалить строки Users, Everyone и Authenticated Users, если они есть. Строки Administrators и SYSTEM оставить: иначе к правам `stud` прибавятся права группы, и отдельная маска не будет видна.
3. Add → ввести `stud` → Check Names → OK. Если `stud` уже есть в списке — открыть его двойным щелчком, а не добавлять второго.
4. Show advanced permissions. Снять все галочки и поставить набор из таблицы ниже. Синхронизацию (Synchronize), если отметилась сама, оставить.
5. Для папки `D:\TEMP_E` в списке Applies to выбрать This folder only. Для диска `E:` — This folder, subfolders and files и включить Replace all child object permission entries with inheritable permission entries from this object. Так `readme.txt` получит те же права, что и диск.
6. OK, пока оба окна не закроются.

Галочки по буквам задания:

| Буква | Галочка |
| --- | --- |
| R | List folder / read data; Read attributes; Read extended attributes; Read permissions |
| W | Create files / write data; Create folders / append data; Write attributes; Write extended attributes |
| X | Traverse folder / execute file |
| D | Delete |
| P | Change permissions |
| O | Take ownership |

Delete subfolders and files не ставить: этой галочки нет в наборе RWXDPO.

### Комбинация 1

На папке `D:\TEMP_E` у `stud` только RX. На диске `E:` у `stud` только RWPO (без Traverse folder / execute file и без Delete).

📸 take screenshot — дополнительные разрешения `stud` на папке, пока окно открыто.
📸 take screenshot — дополнительные разрешения `stud` на диске `E:`, пока окно открыто.

В отчёт: оба кадра. На них должны быть разные галочки.

Проверка в окне STUD. Каждую команду дождаться.

```bat
dir E:\
dir D:\TEMP_E
type E:\readme.txt
type D:\TEMP_E\readme.txt
echo from_disk> E:\from_disk.txt
echo from_folder> D:\TEMP_E\from_folder.txt
```

В отчёт: весь вывод. Отказ в доступе тоже записывать.
📸 take screenshot — окно STUD с этими командами и ответами, пока оно открыто.

### Комбинация 2

Те же два окна Advanced, та же учётная запись `stud`, галочки наоборот: на папке RWPO, на диске RX. На диске снова отметить замену прав у вложенных файлов, чтобы `readme.txt` обновился.

В отчёт: два кадра с галочками, как в комбинации 1.

В окне STUD те же шесть команд.

В отчёт: весь вывод.
📸 take screenshot — окно STUD, пока оно открыто.

Перед этой проверкой в окне ADMIN удалить файлы, которые `stud` успел создать в комбинации 1. Если файла нет, команда просто напишет, что не найден:

```bat
del E:\from_disk.txt
del E:\from_folder.txt
```

Таблица для отчёта. В ячейку — что ответила команда.

| Комбинация | Путь | dir | type | echo |
| --- | --- | --- | --- | --- |
| Папка RX, диск RWPO | `E:\` | | | |
| Папка RX, диск RWPO | `D:\TEMP_E` | | | |
| Папка RWPO, диск RX | `E:\` | | | |
| Папка RWPO, диск RX | `D:\TEMP_E` | | | |

Если по обоим путям результат совпал, так и записать: различий доступа нет. Подгонять третьей маской не нужно.

### Дополнительно: запуск exe по букве и через точку подключения

Продолжение темы исполнения файлов из раздела 4, но для первой машины и для пути: зависит ли запуск от того, идти по букве `E:\` или через точку подключения `D:\TEMP_E`, и что решает — права файла или права вдоль пути. Делать после обеих комбинаций: галочка Replace all child object permission entries стирает явные права вложенных файлов, поэтому права на exe ставятся в самом конце.

Окно ADMIN:

```bat
copy %SystemRoot%\System32\whoami.exe E:\app.exe
```

Права на `E:\app.exe` — процедура из раздела 2: Disable inheritance → удалить Users / Everyone / Authenticated Users, оставить Administrators и SYSTEM → Add `stud` → Show advanced permissions → галочки R (чтение данных) и Traverse folder / execute file. Applies to не важен, это файл.

📸 `31_app_rx.png` — доп. разрешения `stud` на `app.exe`, пока окно открыто.

Окно STUD (если закрыто — `runas /user:stud cmd` в окне ADMIN):

```bat
E:\app.exe
D:\TEMP_E\app.exe
```

Ожидаемо оба запуска печатают `desktop-bcv3lvn\stud`: имя пути роли не играет. Нумерация кадров продолжается после раздела 4.

📸 `32_stud_exec_a.png` — окно STUD, пока открыто.

Второй этап — ADMIN, у `app.exe` снять галочку Traverse folder / execute file (останется R).

📸 `33_app_r.png` — R на `app.exe` без Traverse.

Окно STUD — те же две команды запуска. Ожидаемо обе дают «Отказано в доступе»: для запуска нужны R и X одновременно. Если результат отличается — записать как есть.

📸 `34_stud_exec_b.png` — окно STUD, пока открыто.

В отчёт: короткая секция после «Права на папку и на диск» — команды, оба кадра STUD и вывод о том, что путь (буква или точка подключения) на запуск не влияет.

## 3. Ссылки

Раздел выполняется на **другой машине** (не та, что в разделах 1–2): Windows 11, окружение собирается с нуля. Точка подключения `D:\TEMP_E` из раздела 1 не создаётся — для ссылок она не нужна.

Окна здесь:

- `ADMIN` — командная строка, запущенная от администратора (обычный аккаунт владельца машины).
- `STUD` — cmd от `stud`: в окне ADMIN выполнить `runas /user:stud cmd`, ввести пароль.

Скриншоты — `Win+Shift+S`, класть в `lab4/report/images/` под указанным именем. Нумерация кадров продолжается после `12_stud_rx.png`. Подписи галочек ниже — из английского UI (как в разделе 2), на русской Windows те же по смыслу.

### Окружение (блок 0)

Окно ADMIN. Сначала имя машины и свободные буквы дисков:

```bat
whoami
hostname
fsutil fsinfo drives
```

Путь под виртуальный диск выбрать на диске с местом; ниже всюду `C:\lab4\vol.vhdx`, буква `E:` — если свободна, иначе ближайшая свободная.

Учётная запись `stud` (пароль вводится скрыто, дважды; должен проходить политику сложности):

```bat
net user stud /add *
net user
```

В списке `net user` должна появиться строка `stud`.

В отчёт: имя машины из `whoami`, факт пересоздания окружения.
📸 `13_env.png` — окно с `whoami`, `hostname` и `net user` со свежей учёткой, пока открыто.

Диск — те же команды diskpart, что в первой половине («Уже сделано»):

```bat
mkdir C:\lab4
diskpart
```

внутри diskpart:

```
create vdisk file="C:\lab4\vol.vhdx" maximum=64 type=expandable
select vdisk file="C:\lab4\vol.vhdx"
attach vdisk
create partition primary
format fs=ntfs quick label=LAB4
assign letter=E
exit
```

```bat
fsutil fsinfo volumeinfo E:
```

📸 `14_disk.png` — `volumeinfo E:`, пока открыто. Серийный номер будет не `0xfe184d8f` — это нормально, диск новый.

### Создание ссылок (блок 1)

Окно ADMIN:

```bat
mkdir E:\links
echo target> E:\links\file.txt
mkdir E:\links\dir
echo inside> E:\links\dir\inside.txt
mklink /H E:\links\file_hard.txt E:\links\file.txt
mklink E:\links\file_sym.txt E:\links\file.txt
mklink /D E:\links\dir_sym E:\links\dir
dir E:\links
```

`dir` помечает `file_sym.txt` как `<SYMLINK>`, `dir_sym` как `<SYMLINKD>`. Жёсткая ссылка выглядит как обычный файл.

В отчёт: три команды `mklink` и вывод `dir`.
📸 `15_links.png` — окно со всеми `mklink` и `dir`, пока открыто.

Каталог жёсткой ссылкой не создаётся. Команда должна закончиться ошибкой, текст ошибки — в отчёт:

```bat
mklink /H E:\links\dir_hard E:\links\dir
```

Ошибку снять в тот же кадр, что и `dir`, — отдельный снимок не нужен.

### Жёсткая ссылка (блок 2)

Открыть Security у `E:\links\file.txt` и у `E:\links\file_hard.txt`. Это один файл: список один и тот же, галочки меняются сразу у обоих имён.

Поставить `stud` набор RX — процедура из раздела 2: Disable inheritance → удалить Users / Everyone / Authenticated Users, оставить Administrators и SYSTEM → Add `stud` → Show advanced permissions → галочки R и X из таблицы. Applies to не важен, это файл.

📸 `16_file_rx.png` — доп. разрешения `stud` на `file.txt`, пока окно открыто.
📸 `17_file_hard_rx.png` — то же на `file_hard.txt`. Списки должны совпасть.

Окно STUD:

```bat
type E:\links\file.txt
type E:\links\file_hard.txt
echo hard> E:\links\file_hard.txt
```

В отчёт: вывод. Ожидаемо чтение проходит по обоим именам, запись не проходит тоже по обоим: отдельного списка у жёсткой ссылки нет.
📸 `18_stud_hard.png` — окно STUD, пока открыто.

### Символическая ссылка на файл (блок 3)

У цели `E:\links\file.txt` остаётся RX из блока 2, ничего менять не нужно. У ссылки `E:\links\file_sym.txt` поставить `stud` набор RWPO по той же процедуре. Если после OK окно ссылки показывает те же галочки, что и цель, — открылись свойства цели: закрыть и открыть свойства именно `file_sym.txt` из списка `dir`, где у файла пометка `<SYMLINK>`.

Если Проводник упорно показывает права цели, поставить RWPO самой ссылке из cmd администратора (`/L` — применить к самой ссылке, а не к цели):

```bat
icacls E:\links\file_sym.txt /L /grant stud:(RD,RA,REA,RC,WD,AD,WA,WEA,WDAC,WO)
icacls E:\links\file_sym.txt /L
```

📸 `19_sym_target_rx.png` — доп. разрешения цели (RX), пока окно открыто.
📸 `20_sym_link_rwpo.png` — доп. разрешения ссылки (RWPO): окно галочек или, в fallback-варианте, окно cmd с командой `icacls /L /grant` и её выводом. Галочки/маски должны различаться.

Окно STUD:

```bat
type E:\links\file.txt
type E:\links\file_sym.txt
echo sym> E:\links\file_sym.txt
```

В отчёт: вывод всех трёх команд. Чьи права решают при доступе через ссылку — цель или сама ссылка — видно только из ответов: записать как есть, без догадок.
📸 `21_stud_sym.png` — окно STUD, пока открыто.

### Символическая ссылка на каталог (блок 4)

У каталога `E:\links\dir` поставить `stud` набор RX, Applies to — This folder, subfolders and files, и включить Replace all child object permission entries (чтобы `inside.txt` читался). У `E:\links\dir_sym` — `stud` набор RWPO, Applies to — This folder only.

📸 `22_dir_rx.png` — доп. разрешения `dir`, пока окно открыто.
📸 `23_dirsym_rwpo.png` — доп. разрешения `dir_sym`, пока окно открыто.

Окно STUD:

```bat
dir E:\links\dir
dir E:\links\dir_sym
type E:\links\dir\inside.txt
type E:\links\dir_sym\inside.txt
```

В отчёт: вывод.
📸 `24_stud_dirsym.png` — окно STUD, пока открыто.

Таблица для отчёта. В ячейку — что ответила команда.

| Объект | Права цели | Права второго имени | Чтение по цели | Чтение по ссылке | Запись |
| --- | --- | --- | --- | --- | --- |
| `file_hard.txt` | RX, список общий | тот же список | | | |
| `file_sym.txt` | RX | RWPO | | | |
| `dir_sym` | RX | RWPO | | | — |

В FAR то же самое делается клавишами `Alt+F6`: в диалоге выбирается тип ссылки и новое имя. Если ссылки уже созданы через `mklink`, FAR не нужен.

## 4. Исполнение файлов (блоки 5–6)

Эксперимент по просьбе преподавателя: как набор прав влияет на запуск программы и чей список решает при запуске через ссылки. Подопытный — копия `whoami.exe` с именем `app.exe`; она печатает имя пользователя, по выводу видно, что запуск удался. Запускает `stud`.

### Подготовка, цель RX, ссылка RWPO (блок 5)

Окно ADMIN:

```bat
copy %SystemRoot%\System32\whoami.exe E:\links\app.exe
mklink /H E:\links\app_hard.exe E:\links\app.exe
mklink E:\links\app_sym.exe E:\links\app.exe
dir E:\links
```

`app_hard.exe` — жёсткая ссылка (второе имя того же файла), `app_sym.exe` — символическая.

Права (процедура из раздела 2, у новых файлов убрать унаследованные Пользователи / Все / Прошедшие проверку):

- `app.exe` — `stud` набор RX;
- ссылке `app_sym.exe` — `stud` набор RWPO (без Траверс).

📸 `25_app_rx.png` — RX на `app.exe`.
📸 `26_app_sym_rwpo.png` — RWPO на `app_sym.exe`.

Окно STUD:

```bat
E:\links\app.exe
E:\links\app_hard.exe
E:\links\app_sym.exe
```

Ожидаемо все три печатают `jarvis-one-6\stud`: у цели есть и R, и X, а при запуске через ссылку решает цель.

📸 `27_stud_exec_a.png` — окно STUD, пока открыто.

### Цель R, ссылка с X (блок 6)

ADMIN, два окна доп. разрешений:

- у `app.exe` снять галочку Траверс папок / выполнение файлов (останется R);
- у `app_sym.exe` поставить ту же галочку (в маске ссылки появится X).

📸 `28_app_r.png` — R на `app.exe`.
📸 `29_app_sym_rwxpo.png` — маска ссылки с X.

Окно STUD — те же три команды запуска. Ожидаемо все три дают «Отказано в доступе»: для запуска нужны R и X одновременно, а проверка через ссылку снова идёт по цели — X ссылки не помогает.

📸 `30_stud_exec_b.png` — окно STUD, пока открыто.

Опционально, X без R: у `app.exe` оставить единственную галочку Траверс, STUD выполняет `E:\links\app.exe` — ожидаем отказ: загрузчику нужно ещё и читать образ. 📸 `35_app_x.png`, `36_stud_exec_x.png`. После проверки вернуть `app.exe` набор RX. Нумерация продолжается после раздела «Дополнительно» из раздела 2.

В отчёт: секция «Запуск исполняемых файлов», таблица по двум этапам, пункт в выводах.

