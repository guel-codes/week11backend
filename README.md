## Starting Database
We have a docker-compose file that will created the database for us with credentials
`npm run db-create`

once this container is created we can use the `db-stop` and `db-start` command to get it running

## Getting into database
Once the database is create you can use a table view like `TablePro`, `PGAdmin`, `Beekkeeper Studio`, etc

or you can connect through the command line:
`docker exec -it backend-db psql -U postgres -d backend-db`

## Seed Data
Once you are in the database you can seed data like this:

```sql
-- Drop table if it already exists
DROP TABLE IF EXISTS books;

-- Create books table
CREATE TABLE books (
    id SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    author TEXT NOT NULL,
    genre TEXT,
    published_year INT,
    is_available BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Insert example books
INSERT INTO books (title, author, genre, published_year, is_available)
VALUES
('The Hobbit', 'J.R.R. Tolkien', 'Fantasy', 1937, true),
('Kindred', 'Octavia E. Butler', 'Science Fiction', 1979, true),
('The Hate U Give', 'Angie Thomas', 'Young Adult', 2017, true),
('Atomic Habits', 'James Clear', 'Self Help', 2018, false),
('The Alchemist', 'Paulo Coelho', 'Fiction', 1988, true),
('Clean Code', 'Robert C. Martin', 'Programming', 2008, true),
('Eloquent JavaScript', 'Marijn Haverbeke', 'Programming', 2011, true),
('Becoming', 'Michelle Obama', 'Memoir', 2018, false),
('Dune', 'Frank Herbert', 'Science Fiction', 1965, true),
('The Psychology of Money', 'Morgan Housel', 'Finance', 2020, true);

-- View all books
SELECT * FROM books;
```

## Starting App

`npm run start-books`