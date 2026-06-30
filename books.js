const express = require("express");
const fs = require("fs/promises");
const app = express();

app.use(express.json());

async function readBooks() {
    const data = await fs.readFile("books.json", "utf8");
    return JSON.parse(data);
}

async function writeBooks(books) {
    await fs.writeFile("books.json", JSON.stringify(books, null, 2));
}

app.get("/books", async (req, res) => {
    try {
        const books = await readBooks();
        res.json(books);
    } catch (err) {
        res.status(500).json({ message: "Error reading books" });
    }
});

app.get("/books/:id", async (req, res) => {
    try {
        const books = await readBooks();
        const id = parseInt(req.params.id);
        const book = books.find(b => b.id === id);

        if (!book) {
            return res.status(404).json({ message: "Book not found" });
        }

        res.json(book);
    } catch (err) {
        res.status(500).json({ message: "Error reading books" });
    }
});

app.get("/books/search", async (req, res) => {
    try{
        const books = await readBooks()
        const searchTitle = req.query.title

        const results = books.filter(book => book.title.toLowercase().includes(searchTitle.toLowerCase()))

        res.json(results)
    }catch(err){
        res.status(500).json({ message: "Error find search term in book titles" });
    }
})

app.post("/books", async (req, res) => {
    try {
        const { title, author, isRead } = req.body;

        if (!title || !author) {
            return res.status(400).json({ message: "Title and author are required" });
        }

        const books = await readBooks();

        const newBook = {
            id: books.length + 1,
            title,
            author,
            isRead: isRead || false
        };

        books.push(newBook);
        await writeBooks(books);

        res.status(201).json(newBook);
    } catch (err) {
        res.status(500).json({ message: "Error saving book" });
    }
});

app.put("/books/:id", async (req, res) => {
    try {
        const id = parseInt(req.params.id);
        const { isRead } = req.body;

        const books = await readBooks();
        const bookIndex = books.findIndex(b => b.id === id);

        if (bookIndex === -1) {
            return res.status(404).json({ message: "Book not found" });
        }

        books[bookIndex] = { ...books[bookIndex], isRead };
        await writeBooks(books);

        res.json(books[bookIndex]);
    } catch (err) {
        res.status(500).json({ message: "Error updating book" });
    }
});

app.delete("/books/:id", async (req, res) => {
    try {
        const id = parseInt(req.params.id);
        const books = await readBooks()

        const newBooks = books.filter((book) => book.id !== id)
        await writeBooks(newBooks);

        res.status(200).json({message: "Book delete successfully"})

    } catch (err){
        res.status(500).json({ message: "Error deleting book" });
    }

})

app.listen(5000, () => {
    console.log("server is running on port 5000");
});