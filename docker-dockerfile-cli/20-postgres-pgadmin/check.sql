SELECT c.title, round(avg(m.points), 1) AS average
FROM courses AS c
JOIN marks AS m ON m.course_id = c.id
GROUP BY c.id, c.title
ORDER BY average DESC, c.title;