-- Q1. Who is the senior most employee based on job title?

SELECT * 
FROM employee
ORDER BY levels DESC
LIMIT 1;

-- Q2. Which countries have the most Invoices?

SELECT COUNT(invoice_id) AS invoice, billing_country AS billing_country
FROM invoice
GROUP BY billing_country
ORDER BY billing_country DESC;

-- Q3. What are top 3 values of total invoice?

SELECT *
FROM invoice
ORDER BY total DESC
LIMIT 3;

-- Q4. Which city has the best customers? We would like to throw a promotional Music Festival in the city we made the most money. 
--     Write a query that returns one city that has the highest sum of invoice totals. Return both the city name & sum of all invoice totals.

SELECT billing_city, SUM(total) AS total
FROM invoice
GROUP BY billing_city
ORDER BY total DESC
LIMIT 1;

-- Q5. Who is the best customer? The customer who has spent the most money will be declared the best customer. 
--     Write a query that returns the person who has spent the most money.

SELECT c.customer_id, c.first_name, c.last_name, SUM(i.total) AS total
FROM customer c
JOIN invoice i ON c.customer_id = i.customer_id
GROUP BY c.customer_id
ORDER BY total DESC
LIMIT 1;

-- Q6. Write a query to return the email, first name, last name, & Genre of all Rock Music listeners. Return your list ordered alphabetically by email starting with A 

SELECT DISTINCT email, first_name, last_name 
FROM customer
JOIN invoice ON customer.customer_id = invoice.customer_id
JOIN invoice_line ON invoice.invoice_id = invoice_line.invoice_id
WHERE track_id 
	IN (SELECT track_id 
	    FROM track
	    JOIN genre ON genre.genre_id = track.genre_id
	    WHERE genre.name LIKE 'Rock')
ORDER BY email;

-- Q7. Let's invite the artists who have written the most rock music in our dataset. 
--     Write a query that returns the Artist name and total track count of the top 10 rock bands.

SELECT artist.artist_id, artist.name, COUNT(track.track_id) AS num_of_songs
FROM artist
JOIN album ON album.artist_id = artist.artist_id
JOIN track ON track.album_id = album.album_id
WHERE genre_id 
	IN (SELECT genre_id 
	    FROM genre
	    WHERE name LIKE 'Rock')
GROUP BY artist.artist_id
ORDER BY num_of_songs DESC
LIMIT 10;

-- Q8. Return all the track names that have a song length longer than the average song length. 
--     Return the Name and Milliseconds for each track. Order by the song length with the longest songs listed first.

SELECT name, milliseconds
FROM track
WHERE milliseconds > (SELECT AVG(milliseconds) as avg_track_length
		      	FROM track)
ORDER BY milliseconds DESC;

-- Q9. Find how much amount spent by each customer on artists. Write a query to return the customer name, artist name, and total spent.

WITH best_selling_artist AS 
	(SELECT artist.artist_id AS artist_id, 
		artist.name AS artist_name, 
		SUM(invoice_line.unit_price * invoice_line.quantity) AS total_spent
	 FROM invoice_line
	 JOIN track ON track.track_id = invoice_line.track_id
	 JOIN album ON album.album_id = track.album_id
	 JOIN artist ON artist.artist_id = album.artist_id
	 GROUP BY 1
	 ORDER BY 3 DESC)
SELECT c.customer_id AS customer_id, 
	c.first_name AS name, 
	bsa.artist_name AS artist_name, 
	SUM(il.unit_price * il.quantity) AS total_spent
FROM invoice i
JOIN customer c ON c.customer_id = i.customer_id
JOIN invoice_line il ON il.invoice_id = i.invoice_id
JOIN track t ON t.track_id = il.track_id
JOIN album al ON al.album_id = t.album_id
JOIN best_selling_artist bsa ON bsa.artist_id = al.artist_id
GROUP BY 1, 2, 3
ORDER BY 4 DESC;

-- Q10. We want to find out the most popular music Genre for each country. 
--      We determine the most popular genre as the genre with the highest amount of purchases. 
--      Write a query that returns each country along with the top Genre. For countries where the maximum number of purchases is shared return all Genres.

WITH popular_genre AS 
	(SELECT COUNT(invoice_line.quantity) AS purchases, 
	 	customer.country, genre.name AS genre_name,
		ROW_NUMBER() 
	 	OVER(PARTITION BY customer.country 
	 ORDER BY COUNT(invoice_line.quantity) DESC)AS row_num 
    FROM invoice_line 
	JOIN invoice ON invoice.invoice_id = invoice_line.invoice_id
	JOIN customer ON customer.customer_id = invoice.customer_id
	JOIN track ON track.track_id = invoice_line.track_id
	JOIN genre ON genre.genre_id = track.genre_id
	GROUP BY 2,3
	ORDER BY 2 ASC, 1 DESC)
SELECT country, genre_name, purchases 
FROM popular_genre 
WHERE row_num <= 1;

-- Q11. Write a query that determines the customer that has spent the most on music for each country. Write a query that returns the country along with the top customer and how much they spent. For countries where the top amount spent is shared, provide all customers who spent this amount.

WITH customer_with_country AS
	(SELECT customer.customer_id, first_name, last_name, billing_country, SUM(total) AS total_spent,
	ROW_NUMBER() OVER(PARTITION BY billing_country ORDER BY SUM(total) DESC) AS row_num
	FROM invoice
	JOIN customer ON customer.customer_id = invoice.customer_id
	GROUP BY 1,2,3,4
	ORDER BY 4, 5 DESC)
SELECT customer_id, first_name, last_name, billing_country, total_spent
FROM customer_with_country
WHERE row_num = 1;

-- Q12. Who are the most popular artists?

SELECT COUNT(invoice_line.quantity) AS purchases, artist.name AS artist_name
FROM invoice_line 
JOIN track ON track.track_id = invoice_line.track_id
JOIN album ON album.album_id = track.album_id
JOIN artist ON artist.artist_id = album.artist_id
GROUP BY 2
ORDER BY 1 DESC;

-- Q13. Which is the most popular song?

SELECT COUNT(invoice_line.quantity) AS purchases, track.name AS song_name
FROM invoice_line 
JOIN track ON track.track_id = invoice_line.track_id
GROUP BY 2
ORDER BY 1 DESC;

-- Q14. What are the average prices of different types of music?

WITH purchases AS
	(SELECT genre.name AS genre, SUM(total) AS total_spent
	FROM invoice
	JOIN invoice_line ON invoice.invoice_id = invoice_line.invoice_id
	JOIN track ON track.track_id = invoice_line.track_id
	JOIN genre ON genre.genre_id = track.genre_id
	GROUP BY 1
	ORDER BY 2)
SELECT genre, CONCAT('$', ROUND(AVG(total_spent))) AS total_spent
FROM purchases
GROUP BY genre;

-- Q15. What are the most popular countries for music purchases?

SELECT COUNT(invoice_line.quantity) AS purchases, customer.country
FROM invoice_line 
JOIN invoice ON invoice.invoice_id = invoice_line.invoice_id
JOIN customer ON customer.customer_id = invoice.customer_id
GROUP BY country
ORDER BY purchases DESC;

-- ============================================================
-- Additional Advanced Queries
-- ============================================================

-- Q16. What is the month-over-month revenue growth (%) for the store?
--      Write a query that returns each month, its total revenue, and the
--      percentage change in revenue compared to the previous month.

WITH monthly_revenue AS (
	SELECT DATE_TRUNC('month', invoice_date) AS month,
		SUM(total) AS revenue
	FROM invoice
	GROUP BY 1
)
SELECT month,
	revenue,
	LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
	ROUND(
		100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
		/ NULLIF(LAG(revenue) OVER (ORDER BY month), 0), 2
	) AS pct_change
FROM monthly_revenue
ORDER BY month;

-- Q17. What is the repeat-customer rate?
--      A "repeat customer" is one who has placed more than one invoice.
--      Write a query that returns total customers, repeat customers,
--      and the repeat-purchase rate as a percentage.

WITH customer_orders AS (
	SELECT customer_id, COUNT(invoice_id) AS num_orders
	FROM invoice
	GROUP BY customer_id
)
SELECT COUNT(*) AS total_customers,
	COUNT(*) FILTER (WHERE num_orders > 1) AS repeat_customers,
	ROUND(
		100.0 * COUNT(*) FILTER (WHERE num_orders > 1) / COUNT(*), 2
	) AS repeat_rate_pct
FROM customer_orders;

-- Q18. Rank customers within each country by total spend, and return only
--      the top 3 per country (using RANK so ties share a position).

WITH customer_spend AS (
	SELECT c.customer_id, c.first_name, c.last_name, c.country,
		SUM(i.total) AS total_spent,
		RANK() OVER (PARTITION BY c.country ORDER BY SUM(i.total) DESC) AS spend_rank
	FROM customer c
	JOIN invoice i ON i.customer_id = c.customer_id
	GROUP BY 1, 2, 3, 4
)
SELECT country, spend_rank, first_name, last_name, total_spent
FROM customer_spend
WHERE spend_rank <= 3
ORDER BY country, spend_rank;

-- Q19. What is each genre's contribution to total revenue, expressed as a
--      running cumulative percentage (useful for a Pareto / 80-20 analysis)?

WITH genre_revenue AS (
	SELECT genre.name AS genre,
		SUM(invoice_line.unit_price * invoice_line.quantity) AS revenue
	FROM invoice_line
	JOIN track ON track.track_id = invoice_line.track_id
	JOIN genre ON genre.genre_id = track.genre_id
	GROUP BY 1
)
SELECT genre,
	revenue,
	ROUND(100.0 * revenue / SUM(revenue) OVER (), 2) AS pct_of_total,
	ROUND(
		100.0 * SUM(revenue) OVER (ORDER BY revenue DESC
			ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
		/ SUM(revenue) OVER (), 2
	) AS cumulative_pct
FROM genre_revenue
ORDER BY revenue DESC;

-- Q20. Which employees (sales support agents) generate the most revenue
--      through their assigned customers, and how many customers does each manage?

SELECT e.employee_id,
	e.first_name || ' ' || e.last_name AS employee_name,
	e.title,
	COUNT(DISTINCT c.customer_id) AS num_customers,
	SUM(i.total) AS total_revenue_managed
FROM employee e
JOIN customer c ON c.support_rep_id = e.employee_id
JOIN invoice i ON i.customer_id = c.customer_id
GROUP BY 1, 2, 3
ORDER BY total_revenue_managed DESC;
