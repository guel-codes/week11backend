const express = require("express");
const fs = require("fs/promises");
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

async function readBooks() {
    const data = await fs.readFile("books.json", "utf8");
    return JSON.parse(data);
}

app.get("/books", async (req, res) => {
    try {
        const books = await pool.query("SELECT * FROM books")
        res.json(books.rows);
    } catch (err) {
        res.status(500).json({ message: "Error reading books" });
    }
});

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

app.get("/books/search", async (req, res) => {
    try {
        const books = await readBooks()
        const searchTitle = req.query.title

        const results = books.filter(book => book.title.toLowercase().includes(searchTitle.toLowerCase()))

        res.json(results)
    } catch (err) {
        res.status(500).json({ message: "Error find search term in book titles" });
    }
})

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

app.listen(3001, () => {
    console.log("server is running on port 3001");
});