const express = require('express');
const router = express.Router();
const OrphanagePost = require('../models/orphanagePost');

// GET all orphanage posts (latest first, optional filter by orphanageName)
router.get('/', async (req, res) => {
  try {
    const { orphanageName } = req.query;
    const filter = orphanageName && orphanageName !== "all" ? { orphanageName } : {};

    const posts = await OrphanagePost.find(filter).sort({ createdAt: -1 });
    res.json(posts);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// POST new orphanage post
router.post('/', async (req, res) => {
  const { title, content, imageUrl, orphanageName } = req.body;
  const post = new OrphanagePost({
    title,
    content,
    imageUrl,
    orphanageName, // 👈 make sure orphanage name is stored
    likes: 0,
    comments: [],
  });

  try {
    const newPost = await post.save();
    res.status(201).json(newPost);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
});

// PUT increment likes
router.put('/:id/like', async (req, res) => {
  try {
    const post = await OrphanagePost.findById(req.params.id);
    if (!post) return res.status(404).json({ message: 'Post not found' });

    post.likes = (post.likes || 0) + 1;
    await post.save();
    res.json(post);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// POST add comment
router.post('/:id/comment', async (req, res) => {
  try {
    const post = await OrphanagePost.findById(req.params.id);
    if (!post) return res.status(404).json({ message: 'Post not found' });

    const { comment } = req.body;
    if (!comment) return res.status(400).json({ message: 'Comment is required' });

    if (!Array.isArray(post.comments)) post.comments = [];
    post.comments.push({ text: comment, createdAt: new Date() });

    await post.save();
    res.json(post);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// ✅ NEW: Get distinct orphanages (for proceeds report dropdown)
router.get('/orphanages/list', async (req, res) => {
  try {
    const orphanages = await OrphanagePost.distinct("orphanageName");
    res.json(orphanages);
  } catch (err) {
    res.status(500).json({ message: "Failed to fetch orphanages" });
  }
});

module.exports = router;
