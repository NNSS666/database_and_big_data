-- Query 1 — Top anime by average user rating (minimum number of votes)
SELECT
  a.anime_id,
  a.name,
  COUNT(*) AS n_votes,
  ROUND(AVG(r.user_rating), 2) AS avg_user_rating
FROM ratings r
JOIN anime a ON a.anime_id = r.anime_id
WHERE r.user_rating BETWEEN 1 AND 10
GROUP BY a.anime_id, a.name
HAVING COUNT(*) >= :min_votes
ORDER BY avg_user_rating DESC, n_votes DESC
LIMIT 20;


-- Query 2 — Best genres by average rating (minimum number of votes)
SELECT
  ag.genre_name,
  COUNT(*) AS n_votes,
  ROUND(AVG(r.user_rating), 2) AS avg_genre_rating
FROM ratings r
JOIN anime_genres ag ON ag.anime_id = r.anime_id
WHERE r.user_rating BETWEEN 1 AND 10
GROUP BY ag.genre_name
HAVING COUNT(*) >= :min_votes
ORDER BY avg_genre_rating DESC, n_votes DESC
LIMIT 15;


-- Query 3 — Ratings distribution (including -1) with percentages
SELECT
  user_rating,
  COUNT(*) AS cnt,
  ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM ratings), 2) AS pct
FROM ratings
GROUP BY user_rating
ORDER BY user_rating;


-- Query 4 — Most active users (minimum total ratings per user)
SELECT
  r.user_id,
  COUNT(*) AS n_ratings_total,
  SUM(CASE WHEN r.user_rating BETWEEN 1 AND 10 THEN 1 ELSE 0 END) AS n_real_votes,
  ROUND(AVG(CASE WHEN r.user_rating BETWEEN 1 AND 10 THEN r.user_rating END), 2) AS avg_given_rating
FROM ratings r
GROUP BY r.user_id
HAVING n_ratings_total >= :min_ratings
ORDER BY n_ratings_total DESC
LIMIT 20;


-- Query 5 — Most controversial anime (highest rating variability / stddev)
SELECT
  a.anime_id,
  a.name,
  COUNT(*) AS n_votes,
  ROUND(AVG(r.user_rating), 2) AS avg_rating,
  ROUND(STDDEV_SAMP(r.user_rating), 2) AS rating_stddev
FROM ratings r
JOIN anime a ON a.anime_id = r.anime_id
WHERE r.user_rating BETWEEN 1 AND 10
GROUP BY a.anime_id, a.name
HAVING COUNT(*) >= 1000
ORDER BY rating_stddev DESC, n_votes DESC
LIMIT 20;


-- Query 6 — Hidden gems (high rating, low members): min votes + max members
SELECT
  a.anime_id,
  a.name,
  a.members,
  COUNT(*) AS n_votes,
  ROUND(AVG(r.user_rating), 2) AS avg_user_rating
FROM ratings r
JOIN anime a ON a.anime_id = r.anime_id
WHERE r.user_rating BETWEEN 1 AND 10
GROUP BY a.anime_id, a.name, a.members
HAVING COUNT(*) >= :min_votes
   AND a.members <= :max_members
ORDER BY avg_user_rating DESC, n_votes DESC
LIMIT 20;
