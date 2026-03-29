import express from "express";
import cors from "cors";
import bodyParser from "body-parser";

const app = express();
app.use(cors());
app.use(bodyParser.json());

let posts = [
  { id: 1, userId: 1, title: "First post", body: "Hello world" },
  { id: 2, userId: 1, title: "Second post", body: "Another post" }
];

// GET /posts
app.get("/posts", (req, res) => {
  res.json(posts);
});

// GET /posts/:id
app.get("/posts/:id", (req, res) => {
  const id = Number(req.params.id);

  const post = posts.find(p => p.id === id);

  if (!post) {
    return res.status(404).json({ message: "Post not found" });
  }

  res.json(post);
});


// CREATE POST
app.post("/posts", (req, res) => {
  const { title, body, userId } = req.body;

  // валідація при створенні
  if (
    typeof title !== "string" ||
    title.trim() === "" ||
    typeof body !== "string" ||
    body.trim() === "" ||
    typeof userId !== "number"
  ) {
    return res.status(400).json({
      message: "Invalid data: title, body must be non-empty strings and userId must be number"
    });
  }

  const newPost = {
    id: posts.length ? Math.max(...posts.map(p => p.id)) + 1 : 1,
    title: title.trim(),
    body: body.trim(),
    userId
  };

  posts.unshift(newPost);

  res.status(201).json(newPost);
});


// UPDATE POST (редагування)
app.put("/posts/:id", (req, res) => {
  const id = Number(req.params.id);
  const { title, body } = req.body;

  const postIndex = posts.findIndex(p => p.id === id);

  if (postIndex === -1) {
    return res.status(404).json({ message: "Post not found" });
  }

  if (
    (title !== undefined && typeof title !== "string") ||
    (body !== undefined && typeof body !== "string")
  ) {
    return res.status(400).json({ message: "Invalid data format" });
  }

  // часткове оновлення (patch-like behavior)
  posts[postIndex] = {
    ...posts[postIndex],
    title: title !== undefined ? title.trim() : posts[postIndex].title,
    body: body !== undefined ? body.trim() : posts[postIndex].body
  };

  res.json(posts[postIndex]);
});


// DELETE /posts/:id
app.delete("/posts/:id", (req, res) => {
  const id = Number(req.params.id);

  const index = posts.findIndex(p => p.id === id);

  if (index === -1) {
    return res.status(404).json({ message: "Post not found" });
  }

  posts.splice(index, 1);

  res.json({ success: true });
});

const PORT = 3000;
app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});