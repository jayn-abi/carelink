const OrphanagePost = require('../models/orphanagePostModel');

// ✅ Get all posts (optionally filter by orphanageName for reports)
const getAllPosts = async (req, res) => {
  try {
    const { orphanageName } = req.query;

    const filter = orphanageName && orphanageName !== "all"
      ? { orphanageName }
      : {};

    const posts = await OrphanagePost.find(filter).sort({ createdAt: -1 });
    res.json(posts);
  } catch (err) {
    console.error("Error fetching posts:", err);
    res.status(500).json({ message: "Failed to fetch posts" });
  }
};

// ✅ Like a post
const likePost = async (req, res) => {
  const { postId } = req.params;
  try {
    const post = await OrphanagePost.findById(postId);
    if (!post) return res.status(404).json({ message: "Post not found" });

    if (typeof post.likes !== "number") post.likes = 0;
    post.likes += 1;

    await post.save();
    res.json(post);
  } catch (err) {
    console.error("Error liking post:", err);
    res.status(500).json({ message: "Failed to like post" });
  }
};

// ✅ Add a comment
const addComment = async (req, res) => {
  const { postId } = req.params;
  const { comment } = req.body;

  if (!comment || comment.trim() === "") {
    return res.status(400).json({ message: "Comment cannot be empty" });
  }

  try {
    const post = await OrphanagePost.findById(postId);
    if (!post) return res.status(404).json({ message: "Post not found" });

    if (!Array.isArray(post.comments)) {
      post.comments = [];
    }

    post.comments.push({
      text: comment,
      createdAt: new Date(),
    });

    await post.save();
    res.json(post);
  } catch (err) {
    console.error("Error adding comment:", err);
    res.status(500).json({ message: "Failed to add comment" });
  }
};

// ✅ Get distinct orphanages (for dropdown in proceeds report)
const getOrphanagesFromPosts = async (req, res) => {
  try {
    const orphanages = await OrphanagePost.distinct("orphanageName");
    res.json(orphanages);
  } catch (err) {
    console.error("Error fetching orphanages from posts:", err);
    res.status(500).json({ message: "Failed to fetch orphanages" });
  }
};

module.exports = { getAllPosts, likePost, addComment, getOrphanagesFromPosts };

