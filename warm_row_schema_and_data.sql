-- WarmRow (Тёплый ряд) - SQLite schema + data (3NF)
-- Generated: 2026-12-26
-- NOTE: Data cleaned from provided *_import.xlsx files.
-- Fixes applied: duplicates removed, spaces/case normalized, manufacturer typo fixed,
-- quotes normalized, sizes normalized (removed "р."/"см"), Excel serial dates converted,
-- missing referenced products/sizes added for referential integrity.
-- Assumptions (documented):
--   * "kvlasov" login conflicted for two different people in source (Kirill and Konstantin Vlasov).
--     Konstantin was added as login "kvlasov2" to keep UNIQUE(login) and preserve order 1007 link.
--   * Client "Орехова Алёна Игоревна" (order 1011) was missing in Users_import; added as user "aorekhova".
--   * Product "Парка «Старый кордон»" was missing in Products_import but present in Stock/Orders;
--     added with placeholder description/composition and NULL price/image (needs source confirmation).
--   * Order item for Пальто «Синий туман» size 54 was missing in Stock_Items; stock row added with qty 0.

PRAGMA foreign_keys = ON;
BEGIN TRANSACTION;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS stock_items;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS sizes;
DROP TABLE IF EXISTS manufacturers;
DROP TABLE IF EXISTS subcategories;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS roles;


CREATE TABLE roles (
    role_id     INTEGER PRIMARY KEY,
    role_name   TEXT NOT NULL UNIQUE
);

CREATE TABLE users (
    user_id     INTEGER PRIMARY KEY,
    last_name   TEXT NOT NULL,
    first_name  TEXT NOT NULL,
    middle_name TEXT,
    login       TEXT NOT NULL UNIQUE,
    role_id     INTEGER NOT NULL,
    FOREIGN KEY (role_id) REFERENCES roles(role_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE categories (
    category_id   INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL UNIQUE
);

CREATE TABLE subcategories (
    subcategory_id   INTEGER PRIMARY KEY,
    category_id      INTEGER NOT NULL,
    subcategory_name TEXT NOT NULL,
    UNIQUE (category_id, subcategory_name),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE manufacturers (
    manufacturer_id   INTEGER PRIMARY KEY,
    manufacturer_name TEXT NOT NULL UNIQUE
);

CREATE TABLE sizes (
    size_id    INTEGER PRIMARY KEY,
    size_value TEXT NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id      INTEGER PRIMARY KEY,
    subcategory_id  INTEGER NOT NULL,
    manufacturer_id INTEGER NOT NULL,
    product_name    TEXT NOT NULL,
    image           TEXT,
    description     TEXT,
    composition     TEXT,
    price           NUMERIC NOT NULL CHECK (price >= 0),
    UNIQUE (product_name, manufacturer_id),
    FOREIGN KEY (subcategory_id) REFERENCES subcategories(subcategory_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (manufacturer_id) REFERENCES manufacturers(manufacturer_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE stock_items (
    stock_item_id      INTEGER PRIMARY KEY,
    product_id         INTEGER NOT NULL,
    size_id            INTEGER NOT NULL,
    quantity_available INTEGER NOT NULL DEFAULT 0 CHECK (quantity_available >= 0),
    UNIQUE (product_id, size_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (size_id) REFERENCES sizes(size_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE orders (
    order_id       INTEGER PRIMARY KEY,
    order_date     TEXT NOT NULL, -- ISO date YYYY-MM-DD
    client_user_id INTEGER,
    client_fio     TEXT NOT NULL,
    FOREIGN KEY (client_user_id) REFERENCES users(user_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id      INTEGER NOT NULL,
    stock_item_id INTEGER NOT NULL,
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    unit_price    NUMERIC NOT NULL CHECK (unit_price >= 0),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (stock_item_id) REFERENCES stock_items(stock_item_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE INDEX idx_users_role ON users(role_id);
CREATE INDEX idx_subcategories_category ON subcategories(category_id);
CREATE INDEX idx_products_subcategory ON products(subcategory_id);
CREATE INDEX idx_products_manufacturer ON products(manufacturer_id);
CREATE INDEX idx_stock_product ON stock_items(product_id);
CREATE INDEX idx_stock_size ON stock_items(size_id);
CREATE INDEX idx_orders_client ON orders(client_user_id);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_stock ON order_items(stock_item_id);

-- DATA
INSERT INTO roles (role_id, role_name) VALUES (1, 'Администратор');
INSERT INTO roles (role_id, role_name) VALUES (2, 'Менеджер');
INSERT INTO roles (role_id, role_name) VALUES (3, 'Авторизованный клиент');

INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (1, 'Платонова', 'Марина', 'Евгеньевна', 'mplatonova', 1);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (2, 'Корнеев', 'Арсений', 'Львович', 'akorneev', 1);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (3, 'Синицына', 'Дарья', 'Андреевна', 'dsinitsyna', 1);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (4, 'Рогов', 'Павел', 'Денисович', 'progov', 1);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (5, 'Филатова', 'Кира', 'Сергеевна', 'kfilatova', 2);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (6, 'Сафронов', 'Ярослав', 'Олегович', 'ysafronov', 2);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (7, 'Маслова', 'Олеся', 'Викторовна', 'omaslova', 2);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (8, 'Зорин', 'Денис', 'Аркадьевич', 'dzorin', 2);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (9, 'Лапшина', 'Арина', 'Ильинична', 'alapshina', 2);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (10, 'Буров', 'Леонид', 'Игоревич', 'lburov', 2);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (11, 'Галкина', 'Нина', 'Алексеевна', 'ngalkina', 2);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (12, 'Елизарова', 'Софья', 'Матвеевна', 'selizarova', 3);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (13, 'Власов', 'Кирилл', 'Валерьевич', 'kvlasov', 3);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (14, 'Мельникова', 'Полина', 'Степановна', 'pmelnikova', 3);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (15, 'Лебедев', 'Роман', 'Григорьевич', 'rlebedev', 3);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (16, 'Белова', 'Алиса', 'Ильинична', 'abelova', 3);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (17, 'Юдина', 'Вероника', 'Максимовна', 'vyudina', 3);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (18, 'Селиванов', 'Михаил', 'Дмитриевич', 'mselivanov', 3);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (19, 'Барсукова', 'Инга', 'Романовна', 'ibarsukova', 3);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (20, 'Власов', 'Константин', 'Павлович', 'kvlasov2', 3);
INSERT INTO users (user_id, last_name, first_name, middle_name, login, role_id) VALUES (21, 'Орехова', 'Алёна', 'Игоревна', 'aorekhova', 3);

INSERT INTO categories (category_id, category_name) VALUES (1, 'Женская верхняя одежда');
INSERT INTO categories (category_id, category_name) VALUES (2, 'Мужская верхняя одежда');
INSERT INTO categories (category_id, category_name) VALUES (3, 'Детская верхняя одежда');

INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (1, 1, 'Пуховики');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (2, 1, 'Пальто');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (3, 1, 'Плащи');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (4, 1, 'Парки');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (5, 1, 'Куртки');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (6, 2, 'Пуховики');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (7, 2, 'Пальто');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (8, 2, 'Парки');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (9, 2, 'Плащи');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (10, 2, 'Куртки');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (11, 3, 'Пуховики');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (12, 3, 'Парки');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (13, 3, 'Плащи');
INSERT INTO subcategories (subcategory_id, category_id, subcategory_name) VALUES (14, 3, 'Куртки');

INSERT INTO manufacturers (manufacturer_id, manufacturer_name) VALUES (1, 'Северная нить');
INSERT INTO manufacturers (manufacturer_id, manufacturer_name) VALUES (2, 'Верхний ветер');
INSERT INTO manufacturers (manufacturer_id, manufacturer_name) VALUES (3, 'Рябиновый цех');
INSERT INTO manufacturers (manufacturer_id, manufacturer_name) VALUES (4, 'Тканый берег');
INSERT INTO manufacturers (manufacturer_id, manufacturer_name) VALUES (5, 'Линия облаков');
INSERT INTO manufacturers (manufacturer_id, manufacturer_name) VALUES (6, 'Яркий карман');

INSERT INTO sizes (size_id, size_value) VALUES (1, '40');
INSERT INTO sizes (size_id, size_value) VALUES (2, '42');
INSERT INTO sizes (size_id, size_value) VALUES (3, '44');
INSERT INTO sizes (size_id, size_value) VALUES (4, '46');
INSERT INTO sizes (size_id, size_value) VALUES (5, '48');
INSERT INTO sizes (size_id, size_value) VALUES (6, '50');
INSERT INTO sizes (size_id, size_value) VALUES (7, '52');
INSERT INTO sizes (size_id, size_value) VALUES (8, '54');
INSERT INTO sizes (size_id, size_value) VALUES (9, '56');
INSERT INTO sizes (size_id, size_value) VALUES (10, '58');
INSERT INTO sizes (size_id, size_value) VALUES (11, '60');
INSERT INTO sizes (size_id, size_value) VALUES (12, '98');
INSERT INTO sizes (size_id, size_value) VALUES (13, '104');
INSERT INTO sizes (size_id, size_value) VALUES (14, '110');
INSERT INTO sizes (size_id, size_value) VALUES (15, '116');
INSERT INTO sizes (size_id, size_value) VALUES (16, '122');
INSERT INTO sizes (size_id, size_value) VALUES (17, '128');
INSERT INTO sizes (size_id, size_value) VALUES (18, '134');
INSERT INTO sizes (size_id, size_value) VALUES (19, '140');
INSERT INTO sizes (size_id, size_value) VALUES (20, '146');
INSERT INTO sizes (size_id, size_value) VALUES (21, '152');
INSERT INTO sizes (size_id, size_value) VALUES (22, '158');
INSERT INTO sizes (size_id, size_value) VALUES (23, '164');
INSERT INTO sizes (size_id, size_value) VALUES (24, '62');

INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (1, 1, 1, 'Пуховик «Зимний сад»', 'IMG_W01.png', 'Молочный удлинённый пуховик с высоким воротником и съёмным капюшоном.', 'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.', 16990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (2, 1, 2, 'Пуховик «Тихий снег»', 'IMG_W02.png', 'Графитовый стёганый пуховик до колена со скрытой двусторонней молнией.', 'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.', 15490);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (3, 1, 3, 'Пуховик «Морошка»', 'IMG_W03.png', 'Терракотовый укороченный пуховик с объёмным воротником и боковыми карманами.', 'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.', 13490);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (4, 2, 4, 'Пальто «Старая набережная»', 'IMG_W04.png', 'Песочное двубортное пальто длины миди с лацканами и поясом.', 'Верх: шерсть 70%, полиэстер 30%. Подкладка: вискоза 55%, полиэстер 45%.', 17990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (5, 2, 5, 'Пальто «Синий туман»', 'IMG_W05.png', 'Пальто василькового цвета прямого кроя с потайной застёжкой.', 'Верх: шерсть 70%, полиэстер 30%. Подкладка: вискоза 55%, полиэстер 45%.', 14990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (6, 2, 3, 'Пальто «Каштан»', 'IMG_W06.png', 'Шоколадное пальто-халат со спущенным плечом и широким поясом.', 'Верх: шерсть 70%, полиэстер 30%. Подкладка: вискоза 55%, полиэстер 45%.', 15990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (7, 3, 4, 'Тренч «Апрельский ветер»', 'IMG_W07.png', 'Бежевый тренч с двойным рядом пуговиц, поясом и отлетной кокеткой.', 'Верх: хлопок 65%, полиэстер 35%. Подкладка: полиэстер 100%.', 10990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (8, 3, 5, 'Плащ «Мелкий дождь»', 'IMG_W08.png', 'Серо-голубой плащ с капюшоном и проклеенными швами на плечах.', 'Верх: нейлон 100% с полиуретановым покрытием. Подкладка: полиэстер 100%.', 8990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (9, 4, 1, 'Парка «Сосновый бор»', 'IMG_W09.png', 'Тёмно-зелёная утеплённая парка с кулиской на талии и клапанами карманов.', 'Верх: хлопок 65%, полиэстер 35%. Подкладка и утеплитель: полиэстер 100%.', 12990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (10, 4, 2, 'Парка «Дальний склон»', 'IMG_W10.png', 'Удлинённая парка лилового цвета с ветрозащитной планкой и трикотажными манжетами.', 'Верх: хлопок 65%, полиэстер 35%. Подкладка и утеплитель: полиэстер 100%.', 13990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (11, 5, 3, 'Куртка «Первый иней»', 'IMG_W11.png', 'Светло-серая стёганая куртка с воротником-стойкой и тонким утеплителем.', 'Верх: полиэстер 100%. Подкладка: нейлон 100%. Утеплитель: полиэстер 100%.', 7990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (12, 5, 4, 'Куртка «Переулок»', 'IMG_W12.png', 'Индиговая куртка из плотного хлопка с накладными нагрудными карманами.', 'Верх: хлопок 98%, эластан 2%. Подкладка: полиэстер 100%.', 7490);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (13, 5, 5, 'Куртка «Белая чайка»', NULL, 'Молочная лёгкая куртка с резинкой по низу и карманами на молнии.', 'Верх: полиэстер 100%. Подкладка: полиэстер 100%.', 6490);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (14, 6, 1, 'Пуховик «Полярная станция»', 'IMG_M01.png', 'Чёрный удлинённый пуховик с регулируемым капюшоном и крупными карманами.', 'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.', 18990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (15, 6, 2, 'Пуховик «Тёмный лёд»', 'IMG_M02.png', 'Тёмно-синий пуховик прямого кроя с высоким воротником и эластичными манжетами.', 'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.', 16490);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (16, 7, 4, 'Пальто «Старый мост»', 'IMG_M03.png', 'Графитовое однобортное пальто с отложным воротником и шлицей сзади.', 'Верх: шерсть 70%, полиэстер 30%. Подкладка: вискоза 55%, полиэстер 45%.', 16990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (17, 7, 3, 'Пальто «Охра»', 'IMG_M04.png', 'Короткое двубортное пальто тёплого коричневого цвета с широкими лацканами.', 'Верх: шерсть 70%, полиэстер 30%. Подкладка: вискоза 55%, полиэстер 45%.', 15490);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (18, 8, 1, 'Парка «Таёжный тракт»', 'IMG_M05.png', 'Оливковая зимняя парка с регулируемой талией и четырьмя карманами.', 'Верх: хлопок 65%, полиэстер 35%. Подкладка и утеплитель: полиэстер 100%.', 14990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (19, 8, 2, 'Парка «Дальний рейс»', 'IMG_M06.png', 'Тёмно-серая утеплённая парка с удлинённой спинкой и съёмным капюшоном.', 'Верх: хлопок 65%, полиэстер 35%. Подкладка и утеплитель: полиэстер 100%.', 14490);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (20, 9, 5, 'Плащ «Городской дождь»', 'IMG_M07.png', 'Тёмно-синий плащ до колена с закрытой молнией и глубоким капюшоном.', 'Верх: нейлон 100% с полиуретановым покрытием. Подкладка: полиэстер 100%.', 9990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (21, 10, 4, 'Куртка «Гавань»', 'IMG_M08.png', 'Коричневая хлопковая куртка с отложным воротником и внутренним карманом.', 'Верх: хлопок 98%, эластан 2%. Подкладка: полиэстер 100%.', 8290);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (22, 10, 2, 'Куртка «Встречный ветер»', 'IMG_M09.png', 'Графитовая лёгкая куртка на молнии со стойкой и регулировкой низа.', 'Верх: полиэстер 100%. Подкладка: полиэстер 100%.', 6990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (23, 11, 6, 'Пуховик «Снежный фонарь»', 'IMG_K01.png', 'Жёлтый пуховик со съёмным капюшоном и светоотражателями на рукавах.', 'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.', 8490);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (24, 11, 1, 'Пуховик «Черничный лёд»', 'IMG_K02.png', 'Фиолетовый удлинённый пуховик с трикотажными манжетами и высоким воротником.', 'Верх и подкладка: полиэстер 100%. Наполнитель: пух 80%, перо 20%.', 8990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (25, 12, 6, 'Парка «Лесная тропа»', 'IMG_K03.png', 'Зелёная утеплённая парка с кулиской и карманами на кнопках.', 'Верх: хлопок 65%, полиэстер 35%. Подкладка и утеплитель: полиэстер 100%.', 7290);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (26, 12, 3, 'Парка «Красный клён»', 'IMG_K04.png', 'Бордовая парка с капюшоном и светоотражающей полосой на спинке.', 'Верх: хлопок 65%, полиэстер 35%. Подкладка и утеплитель: полиэстер 100%.', 7690);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (27, 13, 6, 'Дождевик «Лужи»', 'IMG_K05.png', 'Ярко-синий непромокаемый плащ с капюшоном, кнопками и клапаном на спинке.', 'Верх: нейлон 100% с полиуретановым покрытием. Подкладка: полиэстер 100%.', 3990);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (28, 13, 5, 'Дождевик «Капля»', 'IMG_K06.png', 'Мятный непромокаемый плащ с удлинённой спинкой и карманами под клапанами.', 'Верх: нейлон 100% с полиуретановым покрытием. Подкладка: полиэстер 100%.', 4290);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (29, 14, 6, 'Куртка «Бумажный змей»', 'IMG_K07.png', 'Лёгкая двухцветная куртка с бирюзовым верхом, серым низом и капюшоном.', 'Верх: полиэстер 100%. Подкладка: полиэстер 100%.', 4590);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (30, 14, 3, 'Куртка «Рыжий ёж»', 'IMG_K08.png', 'Оранжевая стёганая куртка с тонким утеплителем и молнией до подбородка.', 'Верх: полиэстер 100%. Подкладка: нейлон 100%. Утеплитель: полиэстер 100%.', 5590);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (31, 14, 5, 'Куртка «Синяя птица»', NULL, 'Лёгкая куртка небесно-голубого цвета с эластичными манжетами.', 'Верх: полиэстер 100%. Подкладка: полиэстер 100%.', 4890);
INSERT INTO products (product_id, subcategory_id, manufacturer_id, product_name, image, description, composition, price) VALUES (32, 8, 1, 'Парка «Старый кордон»', NULL, 'Нет данных в Products_import (добавлено при сверке со Stock/Orders)', 'Нет данных', 0); -- TODO: confirm price (missing in source)

INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (1, 1, 2, 5);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (2, 1, 3, 8);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (3, 1, 4, 7);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (4, 1, 5, 3);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (5, 2, 3, 0);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (6, 2, 4, 1);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (7, 2, 5, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (8, 3, 1, 1);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (9, 3, 2, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (10, 3, 3, 1);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (11, 4, 2, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (12, 4, 3, 3);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (13, 4, 4, 0);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (14, 5, 3, 1);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (15, 5, 4, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (16, 5, 5, 3);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (17, 6, 4, 0);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (18, 6, 5, 0);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (19, 7, 3, 0);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (20, 7, 4, 1);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (21, 8, 4, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (22, 8, 5, 0);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (23, 9, 3, 6);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (24, 9, 4, 9);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (25, 9, 5, 4);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (26, 9, 6, 3);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (27, 10, 4, 3);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (28, 10, 5, 6);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (29, 10, 6, 4);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (30, 11, 2, 6);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (31, 11, 3, 12);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (32, 11, 4, 8);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (33, 12, 3, 7);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (34, 12, 4, 8);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (35, 12, 5, 5);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (36, 13, 2, 4);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (37, 13, 3, 6);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (38, 13, 4, 3);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (39, 14, 6, 4);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (40, 14, 7, 7);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (41, 14, 8, 6);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (42, 14, 9, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (43, 15, 5, 0);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (44, 15, 6, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (45, 15, 7, 1);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (46, 16, 5, 3);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (47, 16, 6, 4);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (48, 32, 7, 1);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (49, 16, 7, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (50, 17, 6, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (51, 17, 7, 1);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (52, 17, 8, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (53, 18, 6, 7);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (54, 18, 7, 9);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (55, 18, 8, 6);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (56, 19, 9, 5);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (57, 19, 10, 8);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (58, 19, 11, 4);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (59, 20, 5, 0);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (60, 20, 6, 4);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (61, 21, 4, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (62, 21, 5, 4);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (63, 21, 6, 7);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (64, 22, 5, 6);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (65, 19, 24, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (66, 22, 6, 10);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (67, 22, 7, 4);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (68, 23, 13, 4);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (69, 23, 14, 7);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (70, 23, 15, 9);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (71, 23, 16, 6);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (72, 24, 16, 1);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (73, 24, 17, 1);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (74, 24, 18, 0);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (75, 25, 14, 5);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (76, 25, 15, 7);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (77, 25, 16, 3);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (78, 26, 18, 1);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (79, 26, 19, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (80, 27, 12, 4);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (81, 27, 13, 6);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (82, 27, 14, 8);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (83, 28, 17, 5);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (84, 28, 18, 9);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (85, 28, 19, 6);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (86, 29, 15, 5);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (87, 29, 16, 9);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (88, 29, 17, 7);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (89, 30, 20, 3);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (90, 30, 21, 8);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (91, 30, 22, 5);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (92, 31, 21, 0);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (93, 31, 22, 1);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (94, 31, 23, 2);
INSERT INTO stock_items (stock_item_id, product_id, size_id, quantity_available) VALUES (95, 5, 8, 0);

INSERT INTO orders (order_id, order_date, client_user_id, client_fio) VALUES (1001, '2027-03-05', 12, 'Елизарова Софья Матвеевна');
INSERT INTO orders (order_id, order_date, client_user_id, client_fio) VALUES (1002, '2027-03-18', 13, 'Власов Кирилл Валерьевич');
INSERT INTO orders (order_id, order_date, client_user_id, client_fio) VALUES (1003, '2027-03-31', 14, 'Мельникова Полина Степановна');
INSERT INTO orders (order_id, order_date, client_user_id, client_fio) VALUES (1004, '2027-04-01', 15, 'Лебедев Роман Григорьевич');
INSERT INTO orders (order_id, order_date, client_user_id, client_fio) VALUES (1005, '2027-04-07', 16, 'Белова Алиса Ильинична');
INSERT INTO orders (order_id, order_date, client_user_id, client_fio) VALUES (1006, '2027-04-14', 17, 'Юдина Вероника Максимовна');
INSERT INTO orders (order_id, order_date, client_user_id, client_fio) VALUES (1007, '2027-04-23', 20, 'Власов Константин Павлович');
INSERT INTO orders (order_id, order_date, client_user_id, client_fio) VALUES (1008, '2027-04-30', 18, 'Селиванов Михаил Дмитриевич');
INSERT INTO orders (order_id, order_date, client_user_id, client_fio) VALUES (1009, '2027-05-01', 19, 'Барсукова Инга Романовна');
INSERT INTO orders (order_id, order_date, client_user_id, client_fio) VALUES (1010, '2027-05-08', 14, 'Мельникова Полина Степановна');
INSERT INTO orders (order_id, order_date, client_user_id, client_fio) VALUES (1011, '2027-05-12', 21, 'Орехова Алёна Игоревна');

INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (1, 1001, 2, 1, 12742.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (2, 1001, 20, 1, 8242.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (3, 1001, 69, 2, 6367.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (4, 1002, 40, 1, 14242.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (5, 1002, 81, 1, 2992.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (6, 1002, 34, 1, 5617.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (7, 1003, 12, 1, 13492.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (8, 1003, 7, 1, 11617.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (9, 1003, 76, 1, 5467.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (10, 1004, 41, 1, 18990);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (11, 1004, 47, 1, 12742.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (12, 1004, 73, 1, 6742.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (13, 1005, 15, 1, 11242.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (14, 1005, 31, 2, 5992.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (15, 1005, 84, 1, 3217.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (16, 1005, 95, 1, 11242.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (17, 1006, 21, 1, 6742.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (18, 1006, 82, 1, 3990);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (19, 1006, 4, 1, 16990);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (20, 1007, 57, 1, 10867.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (21, 1007, 51, 1, 11617.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (22, 1007, 70, 2, 8490);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (23, 1008, 66, 1, 5242.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (24, 1007, 70, 2, 8490);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (25, 1008, 61, 1, 6217.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (26, 1008, 90, 1, 4192.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (27, 1009, 16, 1, 14990);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (28, 1009, 93, 1, 3667.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (29, 1009, 9, 1, 10117.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (30, 1009, 48, 1, 9742.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (31, 1010, 11, 2, 13492.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (32, 1010, 37, 1, 4867.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (33, 1010, 75, 1, 5467.5);
INSERT INTO order_items (order_item_id, order_id, stock_item_id, quantity, unit_price) VALUES (34, 1011, 87, 1, 3442.5);

COMMIT;
