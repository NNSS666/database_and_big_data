CREATE DATABASE IF NOT EXISTS anime_project;
USE anime_project;

CREATE TABLE anime_raw (
  anime_id   INT,
  name       VARCHAR(300),
  genre      TEXT,
  type       VARCHAR(30),
  episodes   VARCHAR(30),   
  rating     VARCHAR(30),   
  members    INT
) ENGINE=InnoDB;

CREATE TABLE rating_raw (
  user_id  INT,
  anime_id INT,
  rating   SMALLINT
) ENGINE=InnoDB;


CREATE TABLE users (
  user_id INT PRIMARY KEY
) ENGINE=InnoDB;

CREATE TABLE anime (
  anime_id         INT PRIMARY KEY,
  name             VARCHAR(300) NOT NULL,
  anime_type       VARCHAR(30),
  episodes         INT NULL,
  anime_avg_rating DECIMAL(4,2) NULL,
  members          INT NOT NULL,

  CONSTRAINT chk_members_nonnegative CHECK (members >= 0),
  CONSTRAINT chk_episodes_positive CHECK (episodes IS NULL OR episodes >= 1),
  CONSTRAINT chk_anime_avg_rating_range CHECK (
    anime_avg_rating IS NULL OR (anime_avg_rating >= 0 AND anime_avg_rating <= 10)
  )
) ENGINE=InnoDB;

CREATE TABLE anime_genres (
  anime_id   INT NOT NULL,
  genre_name VARCHAR(60) NOT NULL,

  PRIMARY KEY (anime_id, genre_name),
  CONSTRAINT fk_anime_genres_anime
    FOREIGN KEY (anime_id) REFERENCES anime(anime_id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE ratings (
  user_id     INT NOT NULL,
  anime_id    INT NOT NULL,
  user_rating SMALLINT NULL,

  PRIMARY KEY (user_id, anime_id),
  CONSTRAINT fk_ratings_user
    FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON DELETE CASCADE,
  CONSTRAINT fk_ratings_anime
    FOREIGN KEY (anime_id) REFERENCES anime(anime_id)
    ON DELETE CASCADE,

  CONSTRAINT chk_user_rating_domain CHECK (
    user_rating IS NULL OR user_rating = -1 OR (user_rating BETWEEN 1 AND 10)
  )
) ENGINE=InnoDB;

CREATE INDEX idx_ratings_anime_id ON ratings(anime_id);
CREATE INDEX idx_ratings_user_id  ON ratings(user_id);
CREATE INDEX idx_anime_genres_genre_name ON anime_genres(genre_name);

LOAD DATA LOCAL INFILE '/Users/nando/Desktop/DB26/anime.csv'
INTO TABLE anime_raw
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(anime_id, name, genre, type, episodes, rating, members);

LOAD DATA LOCAL INFILE '/Users/nando/Desktop/DB26/rating.csv'
INTO TABLE rating_raw
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(user_id, anime_id, rating);

INSERT INTO anime (anime_id, name, anime_type, episodes, anime_avg_rating, members)
SELECT
  ar.anime_id,
  ar.name,
  NULLIF(ar.type, '') AS anime_type,
  CASE
    WHEN ar.episodes IS NULL OR ar.episodes = '' OR ar.episodes = 'Unknown' THEN NULL
    ELSE CAST(ar.episodes AS SIGNED)
  END AS episodes,
  CASE
    WHEN ar.rating IS NULL OR ar.rating = '' THEN NULL
    ELSE CAST(ar.rating AS DECIMAL(4,2))
  END AS anime_avg_rating,
  ar.members
FROM anime_raw ar;

INSERT INTO users(user_id)
SELECT DISTINCT rr.user_id
FROM rating_raw rr
WHERE rr.user_id IS NOT NULL;

INSERT IGNORE INTO ratings(user_id, anime_id, user_rating)
SELECT rr.user_id, rr.anime_id, rr.rating
FROM rating_raw rr
JOIN anime a ON a.anime_id = rr.anime_id
WHERE rr.user_id IS NOT NULL AND rr.anime_id IS NOT NULL;

DROP TEMPORARY TABLE IF EXISTS split_genres;

CREATE TEMPORARY TABLE split_genres (
  anime_id INT NOT NULL,
  genre_name VARCHAR(60) NOT NULL,
  PRIMARY KEY (anime_id, genre_name)
) ENGINE=MEMORY;

INSERT IGNORE INTO split_genres (anime_id, genre_name)
WITH RECURSIVE split AS (
    SELECT
        ar.anime_id,
        TRIM(SUBSTRING_INDEX(ar.genre, ',', 1)) AS genre_name,
        CASE
            WHEN ar.genre LIKE '%,%' THEN TRIM(SUBSTRING(ar.genre, LOCATE(',', ar.genre) + 1))
            ELSE NULL
        END AS rest
    FROM anime_raw ar
    WHERE ar.genre IS NOT NULL AND ar.genre <> ''

    UNION ALL

    SELECT
        anime_id,
        TRIM(SUBSTRING_INDEX(rest, ',', 1)) AS genre_name,
        CASE
            WHEN rest LIKE '%,%' THEN TRIM(SUBSTRING(rest, LOCATE(',', rest) + 1))
            ELSE NULL
        END AS rest
    FROM split
    WHERE rest IS NOT NULL AND rest <> ''
)
SELECT anime_id, genre_name
FROM split
WHERE genre_name <> '';

INSERT IGNORE INTO anime_genres (anime_id, genre_name)
SELECT anime_id, genre_name
FROM split_genres;
