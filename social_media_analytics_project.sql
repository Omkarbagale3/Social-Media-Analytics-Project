-- 📊 Social Media Analytics SQL Project

-- =======================
-- 1. Database Schema (DDL)
-- =======================

-- USERS TABLE
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    signup_date DATE NOT NULL,
    region VARCHAR(50)
);

-- POSTS TABLE
CREATE TABLE posts (
    post_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(user_id),
    content TEXT NOT NULL,
    post_date TIMESTAMP NOT NULL
);

-- LIKES TABLE
CREATE TABLE likes (
    like_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(user_id),
    post_id INT REFERENCES posts(post_id),
    like_date TIMESTAMP NOT NULL
);

-- COMMENTS TABLE
CREATE TABLE comments (
    comment_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(user_id),
    post_id INT REFERENCES posts(post_id),
    comment_text TEXT,
    comment_date TIMESTAMP NOT NULL
);

-- FOLLOWERS TABLE
CREATE TABLE followers (
    follower_id INT REFERENCES users(user_id),
    followed_id INT REFERENCES users(user_id),
    follow_date DATE NOT NULL,
    PRIMARY KEY (follower_id, followed_id)
);

-- =======================
-- 2. Sample Input Data (DML)
-- =======================

-- USERS
INSERT INTO users (username, email, signup_date, region) VALUES
('alice', 'alice@mail.com', '2023-01-10', 'USA'),
('bob', 'bob@mail.com', '2023-01-12', 'UK'),
('charlie', 'charlie@mail.com', '2023-02-05', 'India'),
('david', 'david@mail.com', '2023-03-15', 'Canada'),
('eva', 'eva@mail.com', '2023-03-20', 'Germany');

-- POSTS
INSERT INTO posts (user_id, content, post_date) VALUES
(1, 'Hello world! Excited to join!', '2023-01-11 10:00:00'),
(2, 'First post here!', '2023-01-13 14:00:00'),
(3, 'Loving this platform!', '2023-02-06 09:30:00'),
(1, 'SQL is awesome 😍', '2023-03-01 16:20:00'),
(4, 'Spring vibes 🌸', '2023-03-16 12:15:00'),
(5, 'Traveling to Spain soon!', '2023-03-21 08:45:00');

-- LIKES
INSERT INTO likes (user_id, post_id, like_date) VALUES
(2, 1, '2023-01-11 12:00:00'),
(3, 1, '2023-01-12 15:00:00'),
(1, 2, '2023-01-14 09:00:00'),
(4, 3, '2023-02-06 10:00:00'),
(5, 3, '2023-02-06 10:30:00'),
(2, 4, '2023-03-02 11:00:00'),
(3, 4, '2023-03-02 11:10:00'),
(5, 5, '2023-03-17 13:00:00');

-- COMMENTS
INSERT INTO comments (user_id, post_id, comment_text, comment_date) VALUES
(3, 1, 'Welcome Alice!', '2023-01-11 13:00:00'),
(4, 1, 'Nice to see you here!', '2023-01-11 14:00:00'),
(1, 2, 'Welcome Bob!', '2023-01-13 15:00:00'),
(2, 3, 'Totally agree!', '2023-02-06 11:00:00'),
(5, 4, 'Yes, SQL is great!', '2023-03-01 17:00:00');

-- FOLLOWERS
INSERT INTO followers (follower_id, followed_id, follow_date) VALUES
(2, 1, '2023-01-12'),
(3, 1, '2023-01-12'),
(4, 1, '2023-01-13'),
(1, 2, '2023-01-14'),
(5, 3, '2023-02-07'),
(2, 3, '2023-02-08'),
(1, 4, '2023-03-16'),
(3, 5, '2023-03-21');

-- =======================
-- 3. Analytics Queries
-- =======================

-- Top 3 most active users by posts
SELECT u.username, COUNT(p.post_id) AS total_posts
FROM users u
JOIN posts p ON u.user_id = p.user_id
GROUP BY u.username
ORDER BY total_posts DESC
LIMIT 3;

-- Posts with the highest engagement (likes + comments)
SELECT p.post_id, u.username,
       COUNT(DISTINCT l.like_id) + COUNT(DISTINCT c.comment_id) AS engagement_score
FROM posts p
LEFT JOIN likes l ON p.post_id = l.post_id
LEFT JOIN comments c ON p.post_id = c.post_id
JOIN users u ON p.user_id = u.user_id
GROUP BY p.post_id, u.username
ORDER BY engagement_score DESC
LIMIT 3;

-- Top influencers (most followers)
SELECT u.username, COUNT(f.follower_id) AS followers_count
FROM users u
JOIN followers f ON u.user_id = f.followed_id
GROUP BY u.username
ORDER BY followers_count DESC
LIMIT 3;

-- Monthly new user growth
SELECT DATE_TRUNC('month', signup_date) AS month, COUNT(*) AS new_users
FROM users
GROUP BY DATE_TRUNC('month', signup_date)
ORDER BY month;

-- Average likes per post (per user)
SELECT u.username, 
       ROUND(COUNT(l.like_id) * 1.0 / COUNT(DISTINCT p.post_id), 2) AS avg_likes_per_post
FROM users u
JOIN posts p ON u.user_id = p.user_id
LEFT JOIN likes l ON p.post_id = l.post_id
GROUP BY u.username
ORDER BY avg_likes_per_post DESC;
