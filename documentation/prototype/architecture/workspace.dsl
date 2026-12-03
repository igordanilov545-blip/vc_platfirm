
workspace "RUNC — Платформа Волонтёрского центра" "C4-модель фактически запускаемой локальной версии прототипа." {
    !impliedRelationships false

    model {
        volunteer = person "Волонтёр" "Просматривает мероприятия, выбирает смены, подаёт заявки и отслеживает статус участия."
        teamlead = person "Тимлид" "Рассматривает заявки, формирует команду и фиксирует посещаемость своего мероприятия."
        manager = person "Менеджер" "Создаёт и настраивает мероприятия, управляет набором, просматривает аналитику и отчётность."

        runc = softwareSystem "RUNC — Платформа Волонтёрского центра" "Автоматизирует управление мероприятиями, регистрацию волонтёров, обработку заявок, учёт посещаемости, часов и отчётности." {
            web = container "Django Web Application" "Серверное веб-приложение. Предоставляет интерфейс, аутентификацию, разграничение доступа и бизнес-функции мероприятий, заявок, смен, посещаемости, аналитики и документов. Отдельного SPA-клиента и отдельного API-контейнера нет." "Python 3.12 · Django 5.2.15 · Django Templates · HTML · CSS · JavaScript" "Web Application"

            bot = container "Telegram Bot Process" "Отдельный процесс Telegram-бота. Обрабатывает команды и callback-запросы, отправляет уведомления и использует общие бизнес-правила и слой доступа к данным." "Python 3.12 · aiogram 3.29.1 · long polling" "Bot Process"

            db = container "SQLite Database" "Локальная база данных. Хранит пользователей, роли, мероприятия, смены, заявки, посещаемость, часы, историю участия и записи очереди уведомлений bot_outbox. Web и Bot обращаются к общей базе." "SQLite 3 · файл базы данных" "Database"
        }

        telegram = softwareSystem "Telegram" "Внешняя платформа обмена сообщениями. Пользователи взаимодействуют с ботом через Telegram, бот обращается к Telegram Bot API." "Внешняя система"

        volunteer -> runc "Использует платформу для поиска мероприятий и подачи заявок"
        teamlead -> runc "Управляет заявками, участниками и посещаемостью"
        manager -> runc "Управляет мероприятиями и контролирует результаты"
        volunteer -> telegram "Получает уведомления и отправляет команды боту"
        teamlead -> telegram "Получает уведомления и отправляет команды боту"
        manager -> telegram "Использует доступные команды бота"
        runc -> telegram "Отправляет уведомления через Telegram-бота" "HTTPS · Telegram Bot API"

        volunteer -> web "Просматривает мероприятия, выбирает смену и подаёт заявку" "HTTP · браузер"
        teamlead -> web "Рассматривает заявки и фиксирует участие" "HTTP · браузер"
        manager -> web "Создаёт мероприятия и просматривает аналитику" "HTTP · браузер"

        web -> db "Читает и сохраняет данные; создаёт записи уведомлений в bot_outbox" "Django ORM · SQLite"
        bot -> db "Читает общие данные и bot_outbox; обновляет состояние обработки уведомлений" "Django ORM · SQLite"
        bot -> telegram "Получает обновления через long polling и отправляет сообщения" "HTTPS · Telegram Bot API"
    }

    views {
        systemContext runc "1-context" {
            title "C4 Context — RUNC"
            description "Контекст запускаемой локальной версии: три пользовательские роли, платформа RUNC и внешняя система Telegram."
            include *
            autoLayout lr 235 165
        }

        container runc "2-container" {
            title "C4 Container — RUNC"
            description "Локальный запуск Windows по README.windows.md: Django Web и Telegram Bot работают отдельными процессами и используют общую SQLite-базу."
            include *
            autoLayout lr 235 165
        }

        terminology {
            person "Человек"
            softwareSystem "Программная система"
            container "Контейнер"
        }

        styles {
            element "Element" {
                width 400
                height 240
                fontSize 24
            }

            element "Person" {
                shape Person
                height 300
                background #173654
                color #FFFFFF
            }

            element "Software System" {
                shape RoundedBox
                background #286796
                color #FFFFFF
            }

            element "Внешняя система" {
                background #595959
                color #FFFFFF
            }

            element "Container" {
                background #286796
                color #FFFFFF
            }

            element "Web Application" {
                background #4A365F
                color #FFFFFF
            }

            element "Bot Process" {
                background #477B68
                color #FFFFFF
            }

            element "Database" {
                shape Cylinder
                background #E8D9B7
                color #292630
            }

            relationship "Relationship" {
                fontSize 20
                color #444444
            }
        }
    }
}
