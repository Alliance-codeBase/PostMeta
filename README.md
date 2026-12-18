## PostMeta (/tg/station Downstream)

[![Build Status](https://github.com/Alliance-codeBase/PostMeta/workflows/CI%20Suite/badge.svg)](https://github.com/Alliance-codeBase/PostMeta/actions?query=workflow%3A%22CI+Suite%22)
[![Percentage of issues still open](https://isitmaintained.com/badge/open/Alliance-codeBase/PostMeta.svg)](https://isitmaintained.com/project/Alliance-codeBase/PostMeta)
[![Average time to resolve an issue](https://isitmaintained.com/badge/resolution/Alliance-codeBase/PostMeta.svg)](https://isitmaintained.com/project/Alliance-codeBase/PostMeta)

[![resentment](.github/images/badges/built-with-resentment.svg)](.github/images/comics/131-bug-free.png)
[![technical debt](.github/images/badges/contains-technical-debt.svg)](.github/images/comics/106-tech-debt-modified.png)
[![forinfinityandbyond](.github/images/badges/made-in-byond.gif)](https://www.reddit.com/r/SS13/comments/5oplxp/what_is_the_main_problem_with_byond_as_an_engine/dclbu1a)
[![massmetagit](.github/images/badges/massmeta-github.png)](https://youtu.be/rAaBNT-7oS4?si=YiR8JtsMs7e1VApV)

| Website                 | Link                                                                                             |
| ----------------------- | ------------------------------------------------------------------------------------------------ |
| MassMeta Code           | [https://github.com/Alliance-codeBase/PostMeta/](https://github.com/Alliance-codeBase/PostMeta/) |
| Guide to Modularization | [./modular_meta/modularization_guide_ru.md](./massmeta/modularization_guide.md)                  |
| Our Discord             | [https://discord.gg/2VwaWtZcRh](https://discord.gg/2VwaWtZcRh)                                   |
| /TG/ Website            | [https://www.tgstation13.org](https://www.tgstation13.org)                                       |
| /TG/ Codedocs           | [https://codedocs.tgstation13.org/](https://codedocs.tgstation13.org/)                           |
| /TG/ Coderbus Discord   | [https://discord.gg/Vh8TJp9](https://discord.gg/Vh8TJp9)                                         |

This is MassMeta downstream fork of /tg/station SpaceStation 13.

**Powered by PostMeta crew**

**_RUSSIAN TEXT ALERT_**

**Этот репозиторий основан на ~~форке форка~~ квасе, мммммнн Квас.**

Космическая Станция 13 - это насыщенная паранойей ролевая игра, действие которой разворачивается на фоне бессмысленной металлической ловушки смерти, маскирующейся под космическую станцию, с очаровательными спрайтами, созданными для представления научно-фантастического сеттинга и его опасных оттенков. Получайте удовольствие и выживайте!

## СКАЧИВАНИЕ (На английском)

[Downloading](.github/guides/DOWNLOADING.md)

[Running a server](.github/guides/RUNNING_A_SERVER.md)

[Maps and Away Missions](.github/guides/MAPS_AND_AWAY_MISSIONS.md)

## Компиляция

**Быстрый путь**. Найдите `bin/server.cmd` в этой папке и дважды щелкните по ней, чтобы автоматически создать и разместить сервер на порту 1337.

**Долгий путь**. Найдите `bin/build.cmd` в этой папке и дважды щелкните по ней, чтобы начать сборку. Она состоит из нескольких шагов и может занять около 1-5 минут. Если она закроется, это означает, что она завершила свою работу. Затем вы можете [настроить сервер](.github/guides/RUNNING_A_SERVER.md) просто открывая `tgstation.dmb` в Dream Daemon.

**Компиляция tgstation в Dream Maker устарело и может привести к ошибкам**, таким как `'tgui.bundle.js': cannot find file`.

**[Компиляция в VScode и другие опции запуска (на аглийском)](tools/build/README.md).**

## Ты нужен НАМ

[Гайд по тому как принять участие в разработке (на английском)](.github/CONTRIBUTING.md)

**Если вы хотите, чтобы ваша фича попала в репозиторий на показ игрокам, то велком в `#Code-chat` в [нашем Дискорде](https://discord.gg/qxWZWft7BC).**

[/tg/station HACKMD account (BLOCKED in RU)](https://hackmd.io/@tgstation) - Design documentation here

## LICENSE

All code after [commit 333c566b88108de218d882840e61928a9b759d8f on 2014/12/31 at 4:38 PM PST](https://github.com/tgstation/tgstation/commit/333c566b88108de218d882840e61928a9b759d8f) is licensed under [GNU AGPL v3](https://www.gnu.org/licenses/agpl-3.0.html).

All code before [commit 333c566b88108de218d882840e61928a9b759d8f on 2014/12/31 at 4:38 PM PST](https://github.com/tgstation/tgstation/commit/333c566b88108de218d882840e61928a9b759d8f) is licensed under [GNU GPL v3](https://www.gnu.org/licenses/gpl-3.0.html).
(Including tools unless their readme specifies otherwise.)

See LICENSE and GPLv3.txt for more details.

The TGS DMAPI is licensed as a subproject under the MIT license.

See the footer of [code/\_\_DEFINES/tgs.dm](./code/__DEFINES/tgs.dm) and [code/modules/tgs/LICENSE](./code/modules/tgs/LICENSE) for the MIT license.

All assets including icons and sound are under a [Creative Commons 3.0 BY-SA license](https://creativecommons.org/licenses/by-sa/3.0/) unless otherwise indicated.
