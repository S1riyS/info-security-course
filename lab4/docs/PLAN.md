# План выполнения ЛР №4

Задание — в [TASK.md](TASK.md). На слайде утилита названа `makelink`, в командной строке это `mklink`.

Подопытный диск — виртуальный том `D:\lab4\vol.vhdx` с буквой `E:`, как в задании. Папка точки подключения — `D:\TEMP_E`. Дальше `E:` везде означает этот диск.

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

## 3. Ссылки

Те же права и та же проверка доступа, только вместо точки подключения — два имени одного объекта. Окно ADMIN создаёт ссылки, права снова ставятся в Properties → Security → Advanced по шагам из раздела 2. Окно STUD проверяет доступ.

Сначала в окне ADMIN вернуть диску обычное чтение для `stud`, чтобы создание файлов не упёрлось в комбинацию 2: открыть Advanced диска `E:` и поставить `stud` Read & execute (это RX) на папку, подпапки и файлы, с заменой прав у вложенных.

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

В отчёт: четыре команды `mklink` / `mklink /H` / `mklink /D` и вывод `dir`.
📸 take screenshot — `dir E:\links`, пока окно открыто.

Каталог жёсткой ссылкой не создаётся. Команда ниже должна закончиться ошибкой, текст ошибки — в отчёт:

```bat
mklink /H E:\links\dir_hard E:\links\dir
```

### Жёсткая ссылка

Открыть Security у `E:\links\file.txt` и у `E:\links\file_hard.txt`. Это один файл: список один и тот же, галочки меняются сразу у обоих имён.

Поставить `stud` набор RX (как в разделе 2: убрать Users / Everyone / Authenticated Users, оставить Administrators и SYSTEM). Applies to здесь не важен, это файл.

📸 take screenshot — Security одного и второго имени, пока видно, что список совпадает.

Окно STUD:

```bat
type E:\links\file.txt
type E:\links\file_hard.txt
echo hard> E:\links\file_hard.txt
```

В отчёт: вывод. Ожидаемо чтение проходит по обоим именам, запись не проходит тоже по обоим: отдельного списка у жёсткой ссылки нет.
📸 take screenshot — окно STUD, пока оно открыто.

### Символическая ссылка на файл

У цели `E:\links\file.txt` оставить `stud` набор RX. У ссылки `E:\links\file_sym.txt` поставить `stud` набор RWPO. Списки выставлять по шагам раздела 2. Если после OK окно ссылки показывает те же галочки, что и цель, значит открылись свойства цели: закрыть его и ещё раз открыть свойства именно `file_sym.txt` из списка `dir`, где у файла стоит пометка `<SYMLINK>`.

📸 take screenshot — дополнительные разрешения цели и ссылки, пока окна открыты. Галочки должны различаться.

Окно STUD:

```bat
type E:\links\file.txt
type E:\links\file_sym.txt
echo sym> E:\links\file_sym.txt
```

В отчёт: вывод обоих `type` и `echo`.
📸 take screenshot — окно STUD, пока оно открыто.

### Символическая ссылка на каталог

У каталога `E:\links\dir` поставить `stud` набор RX, Applies to — This folder, subfolders and files, с заменой прав у вложенных (чтобы `inside.txt` читался). У `E:\links\dir_sym` поставить `stud` набор RWPO, Applies to — This folder only.

📸 take screenshot — оба окна дополнительных разрешений, пока открыты.

Окно STUD:

```bat
dir E:\links\dir
dir E:\links\dir_sym
type E:\links\dir\inside.txt
type E:\links\dir_sym\inside.txt
```

В отчёт: вывод.
📸 take screenshot — окно STUD, пока оно открыто.

Таблица для отчёта:

| Объект | Права цели | Права второго имени | Чтение по цели | Чтение по второму имени | Запись |
| --- | --- | --- | --- | --- | --- |
| `file_hard.txt` | RX, список общий | тот же список | | | |
| `file_sym.txt` | RX | RWPO | | | |
| `dir_sym` | RX | RWPO | | | — |

В FAR то же самое делается клавишами `Alt+F6`: в диалоге выбирается тип ссылки и новое имя. Если ссылки уже созданы через `mklink`, FAR не нужен.
