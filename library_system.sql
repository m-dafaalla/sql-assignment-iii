-- Library Management System (PostgreSQL)
-- All SQL from README.md, in order.
-- Create the database first, connect to it, then run this file once:
--   CREATE DATABASE maysara_202512952_library_system;

-- Section 3: Database and Table Creation
CREATE TABLE categories (
    category_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(60) NOT NULL UNIQUE,
    description   TEXT
);

CREATE TABLE members (
    member_id  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(120) NOT NULL UNIQUE,
    phone      VARCHAR(20),
    join_date  DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE books (
    book_id          INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title            VARCHAR(150) NOT NULL,
    author           VARCHAR(100) NOT NULL,
    isbn             VARCHAR(20)  NOT NULL UNIQUE,
    published_year   INT CHECK (published_year BETWEEN 1400 AND 2100),
    price            NUMERIC(8,2) NOT NULL CHECK (price >= 0),
    copies_available INT NOT NULL DEFAULT 1 CHECK (copies_available >= 0),
    category_id      INT NOT NULL,
    CONSTRAINT fk_books_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE loans (
    loan_id       INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    book_id       INT NOT NULL,
    member_id     INT NOT NULL,
    loan_date     DATE NOT NULL,
    due_date      DATE NOT NULL,
    returned_date DATE,
    status        VARCHAR(15) NOT NULL DEFAULT 'Borrowed'
                  CHECK (status IN ('Borrowed', 'Returned', 'Overdue')),
    CONSTRAINT chk_loans_dates CHECK (due_date >= loan_date),
    CONSTRAINT fk_loans_book   FOREIGN KEY (book_id)   REFERENCES books(book_id),
    CONSTRAINT fk_loans_member FOREIGN KEY (member_id) REFERENCES members(member_id)
);

-- Section 4: Initial Data Insertion
INSERT INTO categories (category_name, description) VALUES
('Computer Science', 'Programming, databases, networks and software engineering'),
('Islamic Studies',  'Theology, jurisprudence and Islamic thought'),
('Literature',       'Novels, poetry and essays'),
('Medicine',         'Health sciences and public health'),
('History',          'World and regional history');

INSERT INTO members (full_name, email, phone, join_date) VALUES
('Aisha Ibrahim',  'aisha.ibrahim@example.com',  '+250788000001', '2026-01-15'),
('Omar Hassan',    'omar.hassan@example.com',    '+250788000002', '2026-02-03'),
('Fatima Ali',     'fatima.ali@example.com',     '+250788000003', '2026-03-20'),
('Yusuf Mohamed',  'yusuf.mohamed@example.com',  '+250788000004', '2026-05-11'),
('Mariam Ahmed',   'mariam.ahmed@example.com',   '+250788000005', '2026-08-01');

INSERT INTO books (title, author, isbn, published_year, price, copies_available, category_id) VALUES
('Database System Concepts',  'Silberschatz',  '978-0078022159', 2019, 85.00, 4, 1),
('Clean Code',                'Robert Martin', '978-0132350884', 2008, 45.50, 3, 1),
('Season of Migration to the North', 'Tayeb Salih', '978-0141183855', 1966, 15.00, 2, 3),
('Where There Is No Doctor',  'David Werner',  '978-0942364156', 2013, 20.00, 5, 4),
('A History of the Arab Peoples', 'Albert Hourani', '978-0674017597', 2010, 30.00, 2, 5);

INSERT INTO loans (book_id, member_id, loan_date, due_date, returned_date, status) VALUES
(1, 1, '2026-09-20', '2026-10-04', '2026-10-02', 'Returned'),
(2, 2, '2026-10-01', '2026-10-15', NULL,         'Borrowed'),
(3, 3, '2026-10-10', '2026-10-24', NULL,         'Borrowed'),
(1, 4, '2026-10-20', '2026-11-03', NULL,         'Borrowed'),
(4, 1, '2026-10-22', '2026-11-05', NULL,         'Borrowed');

-- Section 4: Initial Data Insertion
SELECT 'categories' AS table_name, COUNT(*) AS total_rows FROM categories
UNION ALL SELECT 'members', COUNT(*) FROM members
UNION ALL SELECT 'books',   COUNT(*) FROM books
UNION ALL SELECT 'loans',   COUNT(*) FROM loans;

-- Q1.1 Basic retrieval.
SELECT title, author, price FROM books;

-- Q1.2 Conditional retrieval.
SELECT title, author, price FROM books WHERE price > 30;

-- Q1.3 Sorted retrieval.
SELECT title, price FROM books ORDER BY price DESC;

-- Q2.1 INNER JOIN.
SELECT b.title, b.author, c.category_name
FROM books b
INNER JOIN categories c ON b.category_id = c.category_id;

-- Q2.2 LEFT JOIN.
SELECT m.full_name, l.loan_id, l.loan_date, l.status
FROM members m
LEFT JOIN loans l ON m.member_id = l.member_id;

-- Q2.3 Multi-table JOIN.
SELECT l.loan_id, m.full_name, b.title, c.category_name,
       l.loan_date, l.due_date, l.status
FROM loans l
JOIN members    m ON l.member_id   = m.member_id
JOIN books      b ON l.book_id     = b.book_id
JOIN categories c ON b.category_id = c.category_id
ORDER BY l.loan_id;

-- Q3.1 Update one record.
SELECT member_id, full_name, phone FROM members WHERE email = 'omar.hassan@example.com';
UPDATE members SET phone = '+250788999999' WHERE email = 'omar.hassan@example.com';
SELECT member_id, full_name, phone FROM members WHERE email = 'omar.hassan@example.com';

-- Q3.2 Update multiple records.
SELECT book_id, title, price FROM books WHERE category_id = 1;
UPDATE books SET price = ROUND(price * 1.10, 2) WHERE category_id = 1;
SELECT book_id, title, price FROM books WHERE category_id = 1;

-- Q3.3 Conditional update.
SELECT loan_id, due_date, returned_date, status FROM loans
WHERE returned_date IS NULL AND due_date < CURRENT_DATE AND status = 'Borrowed';

UPDATE loans SET status = 'Overdue'
WHERE returned_date IS NULL AND due_date < CURRENT_DATE AND status = 'Borrowed';

SELECT loan_id, due_date, returned_date, status FROM loans ORDER BY loan_id;

-- Q4.1 Rename a column.
ALTER TABLE members RENAME COLUMN phone TO phone_number;
SELECT column_name, data_type FROM information_schema.columns WHERE table_name = 'members';
SELECT member_id, full_name, phone_number FROM members;

-- Q4.2 Change a data type.
ALTER TABLE books
ALTER COLUMN published_year TYPE SMALLINT USING published_year::SMALLINT;
SELECT column_name, data_type FROM information_schema.columns
WHERE table_name = 'books' AND column_name = 'published_year';
SELECT title, published_year FROM books;

-- Q4.3 Add a column.
ALTER TABLE members ADD COLUMN address VARCHAR(150);
SELECT column_name, data_type FROM information_schema.columns
WHERE table_name = 'members' ORDER BY ordinal_position;
SELECT member_id, full_name, phone_number, address FROM members;

-- Q5.1 Insert a single record.
INSERT INTO members (full_name, email, phone_number, address)
VALUES ('Khalid Osman', 'khalid.osman@example.com', '+250788000006', 'Kigali, Gasabo');
SELECT * FROM members WHERE email = 'khalid.osman@example.com';

-- Q5.2 Insert multiple records.
INSERT INTO books (title, author, isbn, published_year, price, copies_available, category_id) VALUES
('Introduction to Algorithms', 'Cormen',        '978-0262046305', 2022, 90.00, 3, 1),
('The Study Quran',            'S. H. Nasr',    '978-0062227621', 2015, 40.00, 4, 2),
('Things Fall Apart',          'Chinua Achebe', '978-0385474542', 1958, 12.00, 6, 3);
SELECT book_id, title, author, price FROM books
WHERE isbn IN ('978-0262046305', '978-0062227621', '978-0385474542');

-- Q5.3 Insert a related record.
INSERT INTO loans (book_id, member_id, loan_date, due_date)
VALUES (
    (SELECT book_id   FROM books   WHERE title = 'Clean Code'),
    (SELECT member_id FROM members WHERE email = 'khalid.osman@example.com'),
    CURRENT_DATE,
    CURRENT_DATE + 14
);
SELECT l.loan_id, m.full_name, b.title, l.loan_date, l.due_date, l.status
FROM loans l
JOIN members m ON l.member_id = m.member_id
JOIN books   b ON l.book_id   = b.book_id
WHERE m.email = 'khalid.osman@example.com';
