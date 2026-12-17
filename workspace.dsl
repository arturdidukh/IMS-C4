workspace "IMS" "Система управління практикою" {

    model {

        student = person "Студент" "Підбирає місце практики та веде щоденник"
        hr = person "Представник компанії (HR)" "Створює пропозиції практики"
        mentor = person "Наставник" "Погоджує плани та перевіряє щоденники"
        coordinator = person "Координатор / Викладач" "Контролює проходження практики"

        lms = softwareSystem "Університетська LMS" "Обмін навчальними даними" {
            tags "External"
        }

        portal = softwareSystem "Кар'єрний портал" "Джерело вимог ринку, перспективна інтеграція" {
            tags "External"
        }

        ims = softwareSystem "IMS" "Автоматизована система підбору місць практики та підтвердження набутих навичок" {

            web = container "Вебзастосунок" "Інтерфейс користувачів системи" "React"

            api = container "Серверний застосунок" "Бізнес-логіка інформаційної системи IMS" "Java / Spring Boot" {

                group "Прикладний шар" {

                    matchingController = component "Контролер підбору практики" "Підбір вакансій, фільтрація пропозицій і збереження вибору" "Spring MVC"

                    diaryController = component "Контролер щоденника" "Створення, перевірка та збереження записів" "Spring MVC"

                    integrationController = component "Контролер інтеграції" "Керування обміном даними із зовнішніми системами" "Spring MVC"
                }

                group "Доменний шар" {

                    matchingService = component "Сервіс метчингу" "Розрахунок відсотка збігу навичок за патерном Strategy" "Java"
                }

                group "Інфраструктурний шар" {

                    userRepository = component "Репозиторій користувачів" "Отримання профілів користувачів та їхніх навичок" "Spring Data JPA"

                    vacancyRepository = component "Репозиторій вакансій" "Отримання вакансій та збереження вибору" "Spring Data JPA"

                    diaryRepository = component "Репозиторій щоденника" "Отримання та збереження записів щоденника" "Spring Data JPA"

                    lmsAdapter = component "Адаптер LMS" "Обмін навчальними даними з університетською LMS" "REST Client"

                    portalAdapter = component "Адаптер кар'єрного порталу" "Перспективне отримання вимог ринку" "REST Client"
                }
            }

            db = container "База даних IMS" "Зберігання профілів, вакансій, планів, щоденників та журналу аудиту" "PostgreSQL" {
                tags "Database"
            }

            worker = container "Фоновий обробник" "Моніторинг активності студентів та формування сповіщень" "Java / Spring Boot"
        }

        student -> ims "Підбирає місце практики, веде щоденник"
        hr -> ims "Публікує пропозиції практики"
        mentor -> ims "Погоджує плани та перевіряє записи"
        coordinator -> ims "Контролює практику та формує відомості"

        ims -> lms "Імпортує списки студентів та експортує підсумкові бали"
        ims -> portal "Отримує вимоги ринку (перспектива)"

        student -> web "Підбирає практику та веде щоденник" "HTTPS"
        hr -> web "Публікує вакансії" "HTTPS"
        mentor -> web "Перевіряє записи та погоджує плани" "HTTPS"
        coordinator -> web "Контролює проходження практики" "HTTPS"

        web -> api "Надсилає запити та отримує результати" "REST API / HTTPS / JSON"

        api -> db "Читає та зберігає дані" "JDBC / SQL"

        worker -> db "Отримує дані для моніторингу активності" "JDBC / SQL"

        api -> lms "Синхронізує навчальні дані" "REST API / HTTPS / JSON"

        api -> portal "Отримує вимоги ринку (перспектива)" "REST API / HTTPS / JSON"

        web -> matchingController "Запити підбору практики" "HTTPS / JSON"

        web -> diaryController "Запити ведення щоденника" "HTTPS / JSON"

        web -> integrationController "Запити синхронізації даних" "HTTPS / JSON"

        matchingController -> matchingService "Розраховує відсоток збігу" "Java"

        matchingController -> userRepository "Отримує профіль навичок" "Java"

        matchingController -> vacancyRepository "Отримує вакансії та зберігає вибір" "Java"

        diaryController -> diaryRepository "Отримує та зберігає записи" "Java"

        integrationController -> lmsAdapter "Ініціює синхронізацію" "Java"

        integrationController -> portalAdapter "Запитує вимоги ринку (перспектива)" "Java"

        userRepository -> db "Отримує профілі та навички" "JDBC / SQL"

        vacancyRepository -> db "Отримує вакансії та зберігає вибір" "JDBC / SQL"

        diaryRepository -> db "Читає та зберігає записи" "JDBC / SQL"

        lmsAdapter -> lms "Передає та отримує навчальні дані" "REST API / HTTPS / JSON"

        portalAdapter -> portal "Отримує вимоги ринку (перспектива)" "REST API / HTTPS / JSON"
        
        deploymentEnvironment "Production" {

            deploymentNode "Серверна інфраструктура" "Середовище розгортання IMS" "Cloud / VPS" {

                deploymentNode "Вебсервер" "Розміщення вебзастосунку" "Linux / Nginx" {
                containerInstance web
                }

                deploymentNode "Сервер застосунків" "Виконання бізнес-логіки та фонових завдань" "Linux / Java 21" {
                    containerInstance api
                    containerInstance worker
                }

                deploymentNode "Сервер бази даних" "Зберігання даних інформаційної системи" "Linux / PostgreSQL" {
                    containerInstance db
                }
            }
        }
    }

    views {

        systemContext ims "C1" {
            include *
            autoLayout lr
        }

        container ims "C2" {
            include *
            autoLayout lr
        }

        component api "C3" {
            include *
            autoLayout lr 500 400
        }
        
        dynamic ims "DynamicUC06" {

            title "UC-06 - Внести запис до щоденника"
        
            student -> web "Відкриває щоденник"
        
            web -> api "Запитує наявні записи"
        
            api -> db "Отримує список записів"
        
            student -> web "Відкриває форму нового запису"
        
            student -> web "Вводить дату та опис робіт"
        
            web -> api "Надсилає запис для перевірки та збереження"
        
            api -> db "Зберігає коректний запис"
        
            autoLayout lr
        }
        
        deployment ims "Production" "Deployment" {

            title "Діаграма розгортання IMS - Production"

            include *
            autoLayout lr
        }

        styles {

            element "Person" {
                shape Person
                background #08427b
                color #ffffff
            }

            element "Software System" {
                background #1168bd
                color #ffffff
            }

            element "External" {
                background #999999
                color #ffffff
            }

            element "Container" {
                background #438dd5
                color #ffffff
            }

            element "Component" {
                background #85bbf0
                color #000000
            }

            element "Database" {
                shape Cylinder
                background #438dd5
                color #ffffff
            }
        }
    }
}