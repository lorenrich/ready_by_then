PRAGMA foreign_keys=OFF;
BEGIN TRANSACTION;
CREATE TABLE events (
        event_id INTEGER PRIMARY KEY AUTOINCREMENT,
        event_name TEXT NOT NULL,
        event_date TEXT NOT NULL,
        event_time TEXT,
        event_serving_time TEXT,
        num_adults INTEGER NOT NULL,
        num_kids INTEGER NOT NULL,
        event_notes TEXT,
        event_status TEXT NOT NULL DEFAULT 'Incomplete'
        );
INSERT INTO events VALUES(1,'A Taco Thanksgiving 🌮','2026-11-27','13:00','13:30',6,4,'A day to be thankful for family and tacos!','Incomplete');
INSERT INTO events VALUES(4,'Weekly Shopping','2026-11-28','13:45','13:45',0,0,'','Incomplete');
CREATE TABLE menus (
        menu_id INTEGER PRIMARY KEY AUTOINCREMENT,
        menu_name TEXT NOT NULL,
        menu_notes TEXT,
        menu_status TEXT NOT NULL DEFAULT 'Incomplete'
        );
INSERT INTO menus VALUES(1,'Thanksgiving Tacos','','Complete');
INSERT INTO menus VALUES(4,'Family Get-together Staples','','Complete');
INSERT INTO menus VALUES(5,'Weekly menu','','Complete');
INSERT INTO menus VALUES(6,'On-hand Groceries','This is the weekly list of groceries to check','Complete');
INSERT INTO menus VALUES(7,'Kids menu','','Complete');
CREATE TABLE menu_recipes (
        menu_id INTEGER NOT NULL,
        recipe_id INTEGER NOT NULL,
        course TEXT,
        batches REAL DEFAULT 1.0,
        PRIMARY KEY (menu_id, recipe_id),
        FOREIGN KEY (menu_id) REFERENCES menus(menu_id) ON DELETE CASCADE,
        FOREIGN KEY (recipe_id) REFERENCES recipes(recipe_id) ON DELETE RESTRICT
        );
INSERT INTO menu_recipes VALUES(1,1,'Main',2.0);
INSERT INTO menu_recipes VALUES(1,5,'Main',1.0);
INSERT INTO menu_recipes VALUES(1,6,'Side',2.0);
INSERT INTO menu_recipes VALUES(1,7,'Side',2.0);
INSERT INTO menu_recipes VALUES(1,9,'Other',1.0);
INSERT INTO menu_recipes VALUES(1,20,'Main',1.0);
INSERT INTO menu_recipes VALUES(1,21,NULL,1.0);
INSERT INTO menu_recipes VALUES(5,13,NULL,2.0);
INSERT INTO menu_recipes VALUES(5,22,NULL,1.0);
INSERT INTO menu_recipes VALUES(5,23,NULL,2.0);
INSERT INTO menu_recipes VALUES(5,24,NULL,1.0);
CREATE TABLE event_menus (
        event_id INTEGER NOT NULL,
        menu_id INTEGER NOT NULL,
        PRIMARY KEY (event_id, menu_id),
        FOREIGN KEY (event_id) REFERENCES events(event_id) ON DELETE CASCADE,
        FOREIGN KEY (menu_id) REFERENCES menus(menu_id) ON DELETE CASCADE
        );
INSERT INTO event_menus VALUES(1,1);
INSERT INTO event_menus VALUES(4,5);
INSERT INTO event_menus VALUES(4,6);
CREATE TABLE recipes (
        recipe_id INTEGER PRIMARY KEY AUTOINCREMENT,
        recipe_name TEXT NOT NULL,
        recipe_type TEXT,
        recipe_yield INTEGER,
        recipe_cooking_vessel TEXT,
        recipe_preheat_temp INTEGER,
        recipe_preheat_unit TEXT,
        recipe_preheat_time INTEGER,
        recipe_cook_time INTEGER,
        recipe_source TEXT,
        recipe_notes TEXT,
        recipe_status TEXT NOT NULL DEFAULT 'Incomplete',
        recipe_prep_time INTEGER
        );
INSERT INTO recipes VALUES(1,'Ground beef taco meat','Entree',8,'Cooktop',0,NULL,0,10,'Natasha''s Kitchen','','Complete',20);
INSERT INTO recipes VALUES(2,'Taco seasoning',NULL,3,NULL,0,NULL,NULL,NULL,'Natasha''s Kitchen','Yields 3 tbsp','Complete',NULL);
INSERT INTO recipes VALUES(3,'Fish Taco meat','Entree',12,'Oven',375,'Fahrenheit',10,30,'Natasha''s Kitchen','','Complete',0);
INSERT INTO recipes VALUES(4,'Fish taco sauce','Side',NULL,NULL,0,NULL,NULL,NULL,NULL,'Ingredients not added yet','Incomplete',NULL);
INSERT INTO recipes VALUES(5,'Chicken taco meat','Entree',12,'Oven',400,'Fahrenheit',10,25,'Damn Delicious','','Complete',15);
INSERT INTO recipes VALUES(6,'Mexican Street Corn Salad','Side',4,'',0,NULL,0,18,'Love & Lemons','Cook time is based on 4 minutes per ear of corn in the microwave.  If grilling, allow 2 minutes per side','Complete',25);
INSERT INTO recipes VALUES(7,'Spanish Rice','Side',4,'Cooktop',0,NULL,0,35,'Love & Lemons','','Complete',15);
INSERT INTO recipes VALUES(8,'Veggie broth','Component',8,'Cooktop',0,NULL,15,90,'How Not to Die','Yields 8 cups, 15 minute preheat is time to bring to boil','Complete',10);
INSERT INTO recipes VALUES(9,'Pico de Gallo','Side',6,'',0,NULL,0,0,'Loren','','Complete',20);
INSERT INTO recipes VALUES(10,'Chicken broth','Component',12,'Cooktop',0,NULL,0,75,'Inspired Taste','Makes ~12 cups broth.  Prep is 15 minutes and the rest is after the broth finishes cooling (diving broth and shredding the chicken)','Complete',60);
INSERT INTO recipes VALUES(11,'Chicken and rice soup','Entree',6,'Cooktop',0,NULL,15,25,'Salt & Lavender','','Complete',14);
INSERT INTO recipes VALUES(12,'Pasta Alfredo with Broccoli and Peas','Entree',6,'Cooktop',0,NULL,0,30,'','Does not include chicken','Complete',30);
INSERT INTO recipes VALUES(13,'Baked Chicken','Entree',6,'Oven',400,'Fahrenheit',10,25,'','','Complete',5);
INSERT INTO recipes VALUES(14,'Chicken spice blend',NULL,4,NULL,0,NULL,NULL,NULL,NULL,'Yields 4 tbsp','Complete',5);
INSERT INTO recipes VALUES(15,'Turkey Chili','Entree',10,'Crock pot',0,NULL,0,360,'Natasha''s Kitchen','','Complete',20);
INSERT INTO recipes VALUES(16,'Cobb salad','Side',6,'',0,NULL,0,0,'Natasha''s Kitchen','','Complete',0);
INSERT INTO recipes VALUES(17,'Ranch dressing','Spice blend',4,'',0,NULL,0,0,'','Yields ~4 tbsp','Incomplete',5);
INSERT INTO recipes VALUES(18,'Ranch spice blend',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'Incomplete',NULL);
INSERT INTO recipes VALUES(20,'Taco Toppings','Toppings',8,'',0,NULL,0,0,'','Yields toppings for 8 tacos','Complete',30);
INSERT INTO recipes VALUES(21,'Hard Shell Tacos','Entree',8,'Oven',325,'Fahrenheit',10,7,'','','Incomplete',2);
INSERT INTO recipes VALUES(22,'Autumn Kale Salad','Side',6,'',0,NULL,0,0,'','','Complete',0);
INSERT INTO recipes VALUES(23,'Bang Bang Shrimp','Entree',4,'Air fryer',350,'Fahrenheit',3,15,'Alyona''s Cooking','Typically made with side of white rice, included in recipe','Complete',25);
INSERT INTO recipes VALUES(24,'Crunchwrap Supreme','Entree',8,'Cooktop',0,NULL,2,20,'Damn Delicious','','Complete',25);
INSERT INTO recipes VALUES(26,'Vegan Nacho Cheese','Sauce',4,NULL,0,NULL,NULL,0,'How Not to Diet',NULL,'Complete',10);
INSERT INTO recipes VALUES(27,'Vegan sour cream','Sauce',NULL,NULL,0,NULL,NULL,0,'Oh She Glows',NULL,'Complete',9);
CREATE TABLE recipe_ingredients (
        ingredient_id INTEGER PRIMARY KEY AUTOINCREMENT,
        recipe_id INTEGER NOT NULL,
        section_id INTEGER,
        ingredient_name TEXT NOT NULL,
        amount REAL,
        unit TEXT,
        prep_timing INTEGER,
        FOREIGN KEY (recipe_id) REFERENCES recipes(recipe_id) ON DELETE CASCADE,
        FOREIGN KEY (section_id) REFERENCES recipe_sections(section_id) 
            ON DELETE SET NULL
        );
INSERT INTO recipe_ingredients VALUES(13,2,4,'Chili powder',1.0,'Tbsp',2);
INSERT INTO recipe_ingredients VALUES(14,2,4,'Ground cumin',2.0,'tsp',2);
INSERT INTO recipe_ingredients VALUES(15,2,4,'Smoked or regular paprika',1.0,'tsp',2);
INSERT INTO recipe_ingredients VALUES(16,2,4,'Salt',0.75,'tsp',2);
INSERT INTO recipe_ingredients VALUES(17,2,4,'Black pepper',0.5,'tsp',2);
INSERT INTO recipe_ingredients VALUES(18,2,4,'Garlic powder',0.5,'tsp',2);
INSERT INTO recipe_ingredients VALUES(19,2,4,'Onion powder',0.5,'tsp',2);
INSERT INTO recipe_ingredients VALUES(20,2,4,'Dried oregano',0.5,'tsp',2);
INSERT INTO recipe_ingredients VALUES(21,2,4,'Red pepper flakes',0.100000000000000005,'tsp',2);
INSERT INTO recipe_ingredients VALUES(27,1,7,'Ground beef 93/7',1.0,'lb',1);
INSERT INTO recipe_ingredients VALUES(28,1,7,'Yellow onion',1.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(29,1,7,'Garlic',2.0,'cloves',1);
INSERT INTO recipe_ingredients VALUES(30,1,7,'Tomato paste',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(31,3,8,'White fish (tilapia or cod)',1.5,'lb',1);
INSERT INTO recipe_ingredients VALUES(32,3,8,'Ground cumin',0.5,'tsp',1);
INSERT INTO recipe_ingredients VALUES(33,3,8,'Cayenne pepper',0.5,'tsp',1);
INSERT INTO recipe_ingredients VALUES(34,3,8,'Salt',0.25,'tsp',1);
INSERT INTO recipe_ingredients VALUES(35,3,8,'Black pepper',0.25,'tsp',1);
INSERT INTO recipe_ingredients VALUES(36,3,8,'Olive oil',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(37,3,8,'Small flour tortillas',12.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(38,3,9,'Red cabbage',3.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(39,3,9,'Roma tomatoes',2.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(40,3,9,'Cilantro',2.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(41,3,9,'Vegan feta cheese',1.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(42,3,9,'Lime',3.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(51,6,12,'Ears of corn',4.0,'ears',1);
INSERT INTO recipe_ingredients VALUES(52,6,12,'Olive oil',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(53,6,12,'Vegan mayo',1.5,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(54,6,12,'Garlic',1.0,'cloves',1);
INSERT INTO recipe_ingredients VALUES(55,6,12,'Lime',1.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(56,6,12,'Green onions',0.299999999999999988,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(57,6,12,'Vegan feta cheese',0.25,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(58,6,12,'Cilantro',0.25,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(59,6,12,'Smoked paprika',0.25,'tsp',1);
INSERT INTO recipe_ingredients VALUES(60,6,12,'Jalapeno',1.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(61,6,12,'Salt',0.25,'tsp',1);
INSERT INTO recipe_ingredients VALUES(92,9,17,'Roma tomatoes',5.0,'tomatoes',2);
INSERT INTO recipe_ingredients VALUES(93,9,17,'Red onion',0.5,NULL,2);
INSERT INTO recipe_ingredients VALUES(94,9,17,'Jalapeno',0.5,NULL,2);
INSERT INTO recipe_ingredients VALUES(95,9,17,'Cilantro',1.0,'cup(s)',2);
INSERT INTO recipe_ingredients VALUES(96,9,17,'Garlic',3.0,'cloves',2);
INSERT INTO recipe_ingredients VALUES(97,9,17,'Lime',1.0,NULL,2);
INSERT INTO recipe_ingredients VALUES(98,9,17,'Salt',0.100000000000000005,'tsp',2);
INSERT INTO recipe_ingredients VALUES(99,9,17,'Black pepper',0.100000000000000005,'tsp',2);
INSERT INTO recipe_ingredients VALUES(112,11,20,'Olive oil',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(113,11,20,'Yellow onion',1.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(114,11,20,'Celery',3.0,'stalks',1);
INSERT INTO recipe_ingredients VALUES(115,11,20,'Carrot',3.0,'carrots',1);
INSERT INTO recipe_ingredients VALUES(116,11,20,'Fresh garlic',3.0,'cloves',1);
INSERT INTO recipe_ingredients VALUES(117,11,20,'Boneless, skinless chicken thighs',1.0,'lb',1);
INSERT INTO recipe_ingredients VALUES(118,11,20,'Italian seasoning',1.0,'tsp',1);
INSERT INTO recipe_ingredients VALUES(119,11,20,'Salt',0.100000000000000005,'tsp',1);
INSERT INTO recipe_ingredients VALUES(120,11,20,'Black pepper',0.100000000000000005,'tsp',1);
INSERT INTO recipe_ingredients VALUES(121,11,21,'Vegan Parmesan',0.25,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(122,11,21,'Cholula',NULL,NULL,NULL);
INSERT INTO recipe_ingredients VALUES(133,13,23,'Boneless, skinless chicken breasts',1.0,'lb',1);
INSERT INTO recipe_ingredients VALUES(134,13,23,'Olive oil',2.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(139,15,25,'Ground turkey',2.0,'lb',1);
INSERT INTO recipe_ingredients VALUES(140,15,25,'Yellow onion',1.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(141,15,25,'Garlic',4.0,'cloves',1);
INSERT INTO recipe_ingredients VALUES(142,15,25,'Chili powder',2.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(143,15,25,'Ground cumin',2.0,'tsp',1);
INSERT INTO recipe_ingredients VALUES(144,15,25,'Garlic powder',1.0,'tsp',1);
INSERT INTO recipe_ingredients VALUES(145,15,25,'Dried oregano',1.0,'tsp',1);
INSERT INTO recipe_ingredients VALUES(146,15,25,'Salt',1.0,'tsp',1);
INSERT INTO recipe_ingredients VALUES(147,15,25,'Black pepper',0.5,'tsp',1);
INSERT INTO recipe_ingredients VALUES(148,15,25,'Black beans',1.0,'can',1);
INSERT INTO recipe_ingredients VALUES(149,15,25,'Kidney beans',1.0,'can',1);
INSERT INTO recipe_ingredients VALUES(150,15,25,'Diced tomatoes',1.0,'can',1);
INSERT INTO recipe_ingredients VALUES(151,15,25,'Diced tomatoes and green chilis',1.0,'can',1);
INSERT INTO recipe_ingredients VALUES(152,15,25,'Tomato sauce',1.0,'can',1);
INSERT INTO recipe_ingredients VALUES(159,16,27,'Romaine lettuce',2.0,'head',1);
INSERT INTO recipe_ingredients VALUES(160,16,27,'Grape tomatoes',1.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(161,16,27,'Egg',2.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(162,16,27,'Vegan bacon',6.0,'strips',1);
INSERT INTO recipe_ingredients VALUES(163,16,27,'Vegan feta cheese',1.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(164,16,27,'Avocado',1.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(165,17,28,'Vegan mayo',0.75,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(166,17,28,'Plant milk',1.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(167,17,28,'Lemon juice',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(168,12,29,'Pasta',8.0,'oz',1);
INSERT INTO recipe_ingredients VALUES(169,12,29,'Broccoli',3.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(170,12,29,'Green peas',2.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(171,12,29,'Cashews',1.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(172,12,29,'Nutritional yeast',2.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(173,12,29,'Miso paste',2.0,'tsp',1);
INSERT INTO recipe_ingredients VALUES(174,12,29,'Avocado',0.5,'avocado',1);
INSERT INTO recipe_ingredients VALUES(175,12,29,'Lemon juice',2.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(176,12,29,'Vegan Parmesan',2.0,'Tbsp',0);
INSERT INTO recipe_ingredients VALUES(177,12,29,'Black pepper',0.100000000000000005,'tsp',0);
INSERT INTO recipe_ingredients VALUES(178,12,29,'Cauliflower gnocchi',1.0,'pkg',1);
INSERT INTO recipe_ingredients VALUES(179,5,30,'Boneless, skinless chicken thighs',3.0,'lb',1);
INSERT INTO recipe_ingredients VALUES(180,5,30,'Chili powder',4.0,'tsp',2);
INSERT INTO recipe_ingredients VALUES(181,5,30,'Ground cumin',2.0,'tsp',2);
INSERT INTO recipe_ingredients VALUES(182,5,30,'Smoked paprika',2.0,'tsp',2);
INSERT INTO recipe_ingredients VALUES(183,5,30,'Dried oregano',2.0,'tsp',2);
INSERT INTO recipe_ingredients VALUES(184,5,30,'Garlic powder',1.0,'tsp',2);
INSERT INTO recipe_ingredients VALUES(185,5,30,'Salt',0.100000000000000005,'tsp',2);
INSERT INTO recipe_ingredients VALUES(186,5,30,'Black pepper',0.100000000000000005,'tsp',2);
INSERT INTO recipe_ingredients VALUES(192,10,31,'Whole chicken',4.5,'lb',1);
INSERT INTO recipe_ingredients VALUES(193,10,31,'Whole peppercorns',5.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(194,10,31,'Fresh garlic',2.0,'cloves',1);
INSERT INTO recipe_ingredients VALUES(195,10,31,'Dried thyme',0.25,'tsp',1);
INSERT INTO recipe_ingredients VALUES(196,10,31,'Bay leaf',1.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(197,10,31,'Salt',0.25,'tsp',1);
INSERT INTO recipe_ingredients VALUES(198,8,32,'Carrot',2.0,'carrots',1);
INSERT INTO recipe_ingredients VALUES(199,8,32,'Celery',2.0,'stalks',1);
INSERT INTO recipe_ingredients VALUES(200,8,32,'Red onion',1.0,'onion',1);
INSERT INTO recipe_ingredients VALUES(201,8,32,'Fresh parsley',0.299999999999999988,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(202,8,32,'Black pepper',0.5,'tsp',1);
INSERT INTO recipe_ingredients VALUES(203,8,32,'Miso paste',2.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(204,7,33,'Olive oil',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(205,7,33,'White onion',0.5,NULL,1);
INSERT INTO recipe_ingredients VALUES(206,7,33,'White basmati rice',1.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(207,7,33,'Tomato paste',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(208,7,33,'Garlic',2.0,'cloves',1);
INSERT INTO recipe_ingredients VALUES(209,7,33,'Tomato sauce',0.5,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(210,7,33,'Jalapeno or green pepper',1.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(211,7,33,'Salt',0.5,'tsp',1);
INSERT INTO recipe_ingredients VALUES(212,7,33,'Dried oregano',0.25,'tsp',1);
INSERT INTO recipe_ingredients VALUES(213,20,34,'Avocado',1.0,'avocado',0);
INSERT INTO recipe_ingredients VALUES(214,20,34,'Cilantro',1.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(215,20,34,'Jalapeno',1.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(216,20,34,'Romaine lettuce',2.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(217,20,34,'Lime',2.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(218,20,34,'Mexican shredded cheese',1.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(219,20,35,'Taco sauce',1.0,NULL,0);
INSERT INTO recipe_ingredients VALUES(220,20,35,'Cholula',1.0,NULL,0);
INSERT INTO recipe_ingredients VALUES(221,20,35,'Salsa',1.0,NULL,0);
INSERT INTO recipe_ingredients VALUES(222,21,36,'Hard taco shells',8.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(223,22,37,'Kale',2.0,'bunches',1);
INSERT INTO recipe_ingredients VALUES(224,22,37,'Dried cranberries',1.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(225,22,37,'Apple',1.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(226,22,37,'Pecans',1.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(227,22,37,'Vegan feta cheese',0.5,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(228,22,37,'Pomegranate arils',0.299999999999999988,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(229,22,38,'Olive oil',4.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(230,22,38,'Lemon juice',2.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(231,22,38,'Honey',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(232,22,38,'Salt',0.100000000000000005,'tsp',1);
INSERT INTO recipe_ingredients VALUES(233,22,38,'Black pepper',0.100000000000000005,'tsp',1);
INSERT INTO recipe_ingredients VALUES(242,23,41,'White jasmine rice',1.5,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(243,23,41,'Shrimp, peeled and deveined, tails removed',8.0,'oz',1);
INSERT INTO recipe_ingredients VALUES(244,23,41,'Plant milk',1.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(245,23,41,'Lemon juice',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(246,23,41,'Panko',1.5,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(247,23,42,'Mae Ploy Thai Sweet Chili Sauce',0.5,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(248,23,42,'Vegan mayo',1.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(249,23,42,'Sriracha',2.5,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(251,24,44,'12-inch flour tortillas',4.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(252,24,44,'Tostada shells',4.0,NULL,1);
INSERT INTO recipe_ingredients VALUES(253,24,44,'Romaine lettuce',2.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(254,24,44,'Grape tomatoes',1.0,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(256,26,46,'Cashews',0.75,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(257,26,46,'Nutritional yeast',0.299999999999999988,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(258,26,46,'Canned green chilis',2.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(259,26,46,'Apple cider vinegar',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(260,26,46,'Lemon juice',2.0,'tsp',1);
INSERT INTO recipe_ingredients VALUES(261,26,46,'Miso paste',1.0,'tsp',1);
INSERT INTO recipe_ingredients VALUES(262,26,46,'Onion powder',0.5,'tsp',1);
INSERT INTO recipe_ingredients VALUES(263,26,46,'Garlic powder',0.5,'tsp',1);
INSERT INTO recipe_ingredients VALUES(264,26,46,'Ground cumin',0.5,'tsp',1);
INSERT INTO recipe_ingredients VALUES(265,26,46,'Paprika',0.5,'tsp',1);
INSERT INTO recipe_ingredients VALUES(266,26,46,'Ground turmeric',0.25,'tsp',1);
INSERT INTO recipe_ingredients VALUES(267,27,47,'Cashews',0.75,'cup(s)',1);
INSERT INTO recipe_ingredients VALUES(268,27,47,'Lemon juice',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(269,27,47,'Apple cider vinegar',1.0,'tsp',1);
INSERT INTO recipe_ingredients VALUES(270,27,47,'Salt',0.5,'tsp',1);
INSERT INTO recipe_ingredients VALUES(271,14,48,'Salt',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(272,14,48,'Garlic powder',1.0,'Tbsp',1);
INSERT INTO recipe_ingredients VALUES(273,14,48,'Dried parsley',0.5,'tsp',1);
INSERT INTO recipe_ingredients VALUES(274,14,48,'Onion powder',0.75,'tsp',1);
INSERT INTO recipe_ingredients VALUES(275,14,48,'Black pepper',2.5,'tsp',1);
INSERT INTO recipe_ingredients VALUES(276,14,48,'Smoked paprika',2.5,'tsp',1);
CREATE TABLE recipe_components (
        parent_recipe_id INTEGER NOT NULL,
        component_recipe_id INTEGER NOT NULL,
        section_id INTEGER,
        amount REAL,
        unit TEXT,
        prep_timing INTEGER,
        PRIMARY KEY (parent_recipe_id, component_recipe_id),
        CHECK (parent_recipe_id != component_recipe_id),
        FOREIGN KEY (parent_recipe_id) REFERENCES recipes(recipe_id) 
            ON DELETE CASCADE,
        FOREIGN KEY (component_recipe_id) REFERENCES recipes(recipe_id) 
            ON DELETE RESTRICT,
        FOREIGN KEY (section_id) REFERENCES recipe_sections(section_id) 
            ON DELETE SET NULL
        );
INSERT INTO recipe_components VALUES(1,2,7,3.0,'Tbsp',2);
INSERT INTO recipe_components VALUES(3,4,10,1.0,NULL,1);
INSERT INTO recipe_components VALUES(11,10,20,8.0,'cup(s)',1);
INSERT INTO recipe_components VALUES(13,14,23,2.0,'Tbsp',1);
INSERT INTO recipe_components VALUES(17,18,28,1.5,'Tbsp',2);
INSERT INTO recipe_components VALUES(12,8,29,1.5,'cup(s)',2);
INSERT INTO recipe_components VALUES(7,8,33,1.5,'cup(s)',2);
INSERT INTO recipe_components VALUES(24,1,44,1.0,NULL,1);
INSERT INTO recipe_components VALUES(24,26,44,1.0,NULL,1);
INSERT INTO recipe_components VALUES(24,27,44,1.0,NULL,1);
CREATE TABLE recipe_sections (
        section_id INTEGER PRIMARY KEY AUTOINCREMENT,
        recipe_id INTEGER NOT NULL,
        section_name TEXT NOT NULL,
        prep_timing INTEGER,
        FOREIGN KEY (recipe_id) REFERENCES recipes(recipe_id) ON DELETE CASCADE,
        UNIQUE (recipe_id, section_name)
        );
INSERT INTO recipe_sections VALUES(4,2,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(7,1,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(8,3,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(9,3,'Garnish',NULL);
INSERT INTO recipe_sections VALUES(10,3,'Sauce',NULL);
INSERT INTO recipe_sections VALUES(12,6,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(17,9,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(20,11,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(21,11,'Garnish',NULL);
INSERT INTO recipe_sections VALUES(23,13,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(25,15,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(27,16,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(28,17,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(29,12,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(30,5,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(31,10,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(32,8,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(33,7,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(34,20,'Garnish',NULL);
INSERT INTO recipe_sections VALUES(35,20,'Sauce',NULL);
INSERT INTO recipe_sections VALUES(36,21,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(37,22,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(38,22,'Dressing',NULL);
INSERT INTO recipe_sections VALUES(41,23,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(42,23,'Sauce',NULL);
INSERT INTO recipe_sections VALUES(44,24,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(46,26,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(47,27,'Main ingredients',NULL);
INSERT INTO recipe_sections VALUES(48,14,'Main ingredients',NULL);
CREATE TABLE food_and_drinks (
        item_id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_name TEXT NOT NULL UNIQUE COLLATE NOCASE,
        item_type TEXT
        );
INSERT INTO food_and_drinks VALUES(1,'Water','Drink');
INSERT INTO food_and_drinks VALUES(2,'Diet Pepsi','Drink');
INSERT INTO food_and_drinks VALUES(3,'Red Wine','Drink');
INSERT INTO food_and_drinks VALUES(4,'Hard shell tacos',NULL);
INSERT INTO food_and_drinks VALUES(5,'Small flour tortillas',NULL);
INSERT INTO food_and_drinks VALUES(6,'Lettuce',NULL);
INSERT INTO food_and_drinks VALUES(7,'Salsa',NULL);
INSERT INTO food_and_drinks VALUES(8,'Tortilla chips',NULL);
INSERT INTO food_and_drinks VALUES(9,'Mexican shredded cheese',NULL);
INSERT INTO food_and_drinks VALUES(10,'Taco sauce',NULL);
INSERT INTO food_and_drinks VALUES(11,'Limes',NULL);
INSERT INTO food_and_drinks VALUES(12,'Avocado',NULL);
INSERT INTO food_and_drinks VALUES(13,'Jalapenos',NULL);
INSERT INTO food_and_drinks VALUES(14,'Cilantro',NULL);
INSERT INTO food_and_drinks VALUES(15,'Spindrift - lemon',NULL);
INSERT INTO food_and_drinks VALUES(16,'Spindrift - raspberry lime',NULL);
INSERT INTO food_and_drinks VALUES(17,'Spindrift - grapeade',NULL);
INSERT INTO food_and_drinks VALUES(18,'Juice boxes - apple',NULL);
INSERT INTO food_and_drinks VALUES(19,'Juice boxes - strawberry banana',NULL);
INSERT INTO food_and_drinks VALUES(20,'Chicken nuggets - plain',NULL);
INSERT INTO food_and_drinks VALUES(21,'Chicken nuggets - seasoned',NULL);
INSERT INTO food_and_drinks VALUES(22,'French fries',NULL);
INSERT INTO food_and_drinks VALUES(23,'Sweet potato fries',NULL);
INSERT INTO food_and_drinks VALUES(24,'Lemon',NULL);
INSERT INTO food_and_drinks VALUES(25,'Mott''s fruit gummies',NULL);
INSERT INTO food_and_drinks VALUES(26,'Fruit pouches',NULL);
INSERT INTO food_and_drinks VALUES(27,'Bananas',NULL);
INSERT INTO food_and_drinks VALUES(28,'Peanuts',NULL);
INSERT INTO food_and_drinks VALUES(29,'Peanut butter',NULL);
INSERT INTO food_and_drinks VALUES(30,'Jelly',NULL);
INSERT INTO food_and_drinks VALUES(31,'Paul Newman Blue Cheese Dressing',NULL);
INSERT INTO food_and_drinks VALUES(32,'Dave''s Killer Bread',NULL);
INSERT INTO food_and_drinks VALUES(33,'Ezekiel bread',NULL);
INSERT INTO food_and_drinks VALUES(34,'Baked Lays Plain Chips',NULL);
INSERT INTO food_and_drinks VALUES(35,'Meat',NULL);
INSERT INTO food_and_drinks VALUES(36,'Eggs',NULL);
INSERT INTO food_and_drinks VALUES(37,'Apple cider vinegar',NULL);
INSERT INTO food_and_drinks VALUES(38,'Apple sauce',NULL);
INSERT INTO food_and_drinks VALUES(39,'Dave''s soups',NULL);
INSERT INTO food_and_drinks VALUES(40,'Dave''s coffee',NULL);
INSERT INTO food_and_drinks VALUES(41,'Loren''s coffee',NULL);
INSERT INTO food_and_drinks VALUES(42,'Green tea caffeinated',NULL);
INSERT INTO food_and_drinks VALUES(43,'Green tea decaf',NULL);
INSERT INTO food_and_drinks VALUES(44,'Fruit for grandkids',NULL);
INSERT INTO food_and_drinks VALUES(45,'Spindrift',NULL);
INSERT INTO food_and_drinks VALUES(46,'Kids Organic juice boxes (apple and strawberry banana)',NULL);
INSERT INTO food_and_drinks VALUES(47,'Baked Lays BBQ Chips',NULL);
CREATE TABLE menu_items (
        menu_id INTEGER NOT NULL,
        item_id INTEGER NOT NULL,
        course TEXT,
        amount REAL,
        unit TEXT,
        scales_with_guests BOOLEAN DEFAULT 0,
        prep_timing INTEGER,
        PRIMARY KEY (menu_id, item_id),
        FOREIGN KEY (menu_id) REFERENCES menus(menu_id) ON DELETE CASCADE,
        FOREIGN KEY (item_id) REFERENCES food_and_drinks(item_id) 
            ON DELETE RESTRICT
        );
INSERT INTO menu_items VALUES(7,20,'Main',1.0,NULL,0,1);
INSERT INTO menu_items VALUES(7,21,'Main',1.0,NULL,0,1);
INSERT INTO menu_items VALUES(7,22,'Side',1.0,NULL,0,1);
INSERT INTO menu_items VALUES(7,23,'Side',1.0,NULL,0,1);
INSERT INTO menu_items VALUES(7,44,'Side',1.0,NULL,0,1);
INSERT INTO menu_items VALUES(7,24,'Other',1.0,NULL,0,1);
INSERT INTO menu_items VALUES(4,1,NULL,1.0,NULL,1,1);
INSERT INTO menu_items VALUES(4,2,NULL,1.0,NULL,1,2);
INSERT INTO menu_items VALUES(4,26,NULL,1.0,'box',0,1);
INSERT INTO menu_items VALUES(4,46,NULL,1.0,NULL,0,2);
INSERT INTO menu_items VALUES(4,25,NULL,1.0,'box',0,1);
INSERT INTO menu_items VALUES(4,45,NULL,1.0,NULL,0,2);
INSERT INTO menu_items VALUES(1,5,'Main',20.0,'tortillas',0,0);
INSERT INTO menu_items VALUES(1,8,'Other',1.0,NULL,0,1);
INSERT INTO menu_items VALUES(6,37,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,38,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,47,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,27,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,40,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,32,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,39,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,2,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,36,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,33,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,42,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,43,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,30,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,41,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,35,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,9,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,31,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,29,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,28,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,17,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,15,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,16,NULL,1.0,NULL,0,NULL);
INSERT INTO menu_items VALUES(6,10,NULL,1.0,NULL,0,NULL);
CREATE TABLE item_locations (item_name TEXT PRIMARY KEY COLLATE NOCASE, kitchen_location TEXT, store_location TEXT);
DELETE FROM sqlite_sequence;
INSERT INTO sqlite_sequence VALUES('events',4);
INSERT INTO sqlite_sequence VALUES('menus',8);
INSERT INTO sqlite_sequence VALUES('food_and_drinks',47);
INSERT INTO sqlite_sequence VALUES('recipes',27);
INSERT INTO sqlite_sequence VALUES('recipe_sections',48);
INSERT INTO sqlite_sequence VALUES('recipe_ingredients',276);
COMMIT;
