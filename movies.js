const express = require("express");
const { Pool } = require("pg");

const app = express();

const pool = new Pool({
  host: "localhost",
  port: 5432,
  database: "backend-db",
  user: "postgres",
  password: "postgres",
});

app.get("/movies", async (req, res) => {
  try {
    const result = await pool.query(
      "SELECT * FROM movies ORDER BY release_year DESC",
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

app.get("/movies/all", async (req, res) => {
  try {
    const result = await pool.query("SELECT * FROM movies");
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({
      message: `Error reading movies with error message: ${err.message}`,
    });
  }
});

app.get("/genres", async (req, res) => {
  try {
    const result = await pool.query("SELECT * FROM genres");
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ message: "Error reading genres" });
  }
});

app.get("/directors", async (req, res) => {
  try {
    const result = await pool.query("SELECT * FROM directors");
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ message: "Error reading directors" });
  }
});

app.get("/movies/search", async (req, res) => {
  try {
    const { title, genre } = req.query;

    if (!title) {
      return res.status(400).json({ message: "Title is required" });
    }

    const result = await pool.query(
      `SELECT 
      m.title,
      m.release_year,
      m.is_watched,
      d.name as director,
      g.name as genre
      FROM movies m
      JOIN directors d
      ON m.director_id = d.id
      JOIN genres g
      ON m.genre_id = g.id
      WHERE title ILIKE $1 or g.name ILIKE $2`,
      [`%${title}%`,`%${genre}%`]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        message: "No movies found matching your search",
      });
    }

    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

app.listen(3001, () => {
  console.log("server is running on port 3001");
});
