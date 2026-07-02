const express = require("express");
const { Pool } = require("pg")
const app = express();

app.use(express.json());

const pool = new Pool({
    host: "localhost",
    port: 5432,
    database: "backend-db",
    user: "postgres",
    password: "postgres"
})

app.get("/books", async (req, res) => {
    try {
        const result = await pool.query(
            "SELECT * FROM books ORDER BY published_year DESC"
        )
        res.json(result.rows);
    } catch (err) {
        res.status(500).json({ message: "Error reading books" });
    }
});

app.get("/books/available", async (req, res) => {
    try {
        const result = await pool.query(
            "SELECT * FROM books WHERE is_available = true ORDER BY title ASC"
        );
        res.json(result.rows)
    } catch (err) {
        res.status(500).json({ message: "Error fetching available books" })
    }
})

app.get("/books/search", async (req, res) => {
    try {
        const { title } = req.query;

        if (!title) {
            return res.status(400).json({ message: "Title is required" })
        }

        const result = await pool.query(
            "SELECT * FROM books WHERE title ILIKE $1",
            [`%${title}%`] // % is a wildcard that matches any sequence of characters
        )

        if (result.rows.length === 0) {
            return res.status(404).json({ message: "No books found matching your search" })
        }

        res.json(result.rows)
    } catch (err) {
        res.status(500).json({ message: "Error find search term in book titles" });
    }
})

app.get("/books/stats", async (req, res) => {
    try {
        const result = await pool.query(`
            SELECT 
            COUNT(*) AS total, 
            COUNT(*) FILTER (WHERE is_available = true) AS available, 
            COUNT(*) FILTER (WHERE is_available = false) AS unavailable 
            FROM books
        `)

        res.json(result.rows[0])
    } catch (err) {
        res.status(500).json({ message: "Error fetching stats" })
    }
})

app.get("/books/:id", async (req, res) => {
    try {
        const id = parseInt(req.params.id);
        const book = await pool.query("SELECT * FROM books WHERE id = $1", [id])

        if (book.rows.length === 0) {
            return res.status(404).json({ message: "Book not found" });
        }

        res.json(book.rows[0]);
    } catch (err) {
        res.status(500).json({ message: "Error reading books" });
    }
});

app.post("/books", async (req, res) => {
    try {
        const { title, author, genre, published_year, is_available } = req.body;

        if (!title || !author) {
            return res.status(400).json({ message: "Title and author are required" });
        }

        const result = await pool.query(
            `INSERT INTO books (title, author, genre, published_year, is_available)
            VALUES ($1, $2, $3, $4, $5)
            RETURNING *`,
            [title, author, genre, published_year, is_available ?? true]
        )

        res.status(201).json(result.rows[0]);
    } catch (err) {
        res.status(500).json({ message: "Error saving book" });
    }
});

app.put("/books/:id", async (req, res) => {
    try {
        const id = parseInt(req.params.id);
        const { is_available } = req.body;

        const result = await pool.query(
            "UPDATE books SET is_available = $1 WHERE id = $2 RETURNING *",
            [is_available, id]
        )

        if (result.rows.length === 0) {
            return res.status(404).json({ message: "Book not found" });
        }

        res.json(result.rows[0]);
    } catch (err) {
        res.status(500).json({ message: "Error updating book" });
    }
});

app.delete("/books/:id", async (req, res) => {
    try {
        const id = parseInt(req.params.id);

        const result = await pool.query(
            "DELETE FROM books WHERE id = $1 RETURNING *",
            [id]
        )

        if (result.rows.length === 0) {
            return res.status(404).json({ message: "Book not found" });
        }

        res.status(200).json({ message: "Book delete successfully" })

    } catch (err) {
        res.status(500).json({ message: "Error deleting book" });
    }

})

app.get("/books/genre/:genre", async (req, res) => {
    try {
        const { genre } = req.params;

        const result = await pool.query(
            "SELECT * FROM books WHERE genre ILIKE $1 ORDER BY title ASC",
            [genre]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({ message: `No books found in genre: ${genre}` });
        }

        res.json(result.rows);
    } catch (err) {
        res.status(500).json({ message: "Error fetching books by genre" });
    }
});

app.listen(3001, () => {
    console.log("server is running on port 3001");
});