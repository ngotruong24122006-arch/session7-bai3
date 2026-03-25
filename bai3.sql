CREATE TABLE post (
    post_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT,
    tags TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_public BOOLEAN DEFAULT TRUE
);

CREATE TABLE post_like (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, post_id)
);

create index idx_post_content
on post
using gin (to_tsvector('english', content));

explain analyze
select *
from post
where to_tsvector('english', content) @@ to_tsquery('keyword');

create index idx_post_tags
on post
using gin (tags);

explain analyze 	
select *
from post
where tags @> array['travel'];

create index idx_post_recent_public
on post(created_at desc)
where is_public = true;

explain analyze 	
select *
from post
where is_public = true
and created_at >= now() - interval '7 days';

create index idx_post_user_created
on post(user_id, created_at desc);

explain analyze
select *
from post
where user_id in (1, 2, 3, 4)
order by created_at desc;

/*
	Composite index (user_id, created_at desc):
		tối ưu filter theo user_id
		đồng thời hỗ trợ sắp xếp theo created_at
	PostgreSQL có thể:
		dùng Index Scan
		tránh Sort → nhanh hơn				
*/