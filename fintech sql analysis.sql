
/* Revenue Analytics
1. Total Revenue by Customer Segment

*/
SELECT customer_segment, sum(annual_bank_revenue) as total_revenue 
from fintech
group by customer_segment
order by total_revenue desc;

-- 2. Average Revenue per Customer Segment
select customer_segment,avg(annual_bank_revenue) as avg_revenue 
from fintech
group by customer_segment
order by avg_revenue desc;

-- 3. Top 10 Customers by CLV
select customer_id,customer_segment,customer_lifetime_value 
from fintech 
order by customer_lifetime_value desc
limit 10;

-- 4. Revenue by City
select city,sum(annual_bank_revenue) as revenue 
from fintech 
group by city
order by revenue desc;

-- 5. Revenue by Product Type

select product_type, sum(annual_bank_revenue) as revenue 
from fintech 
group by product_type
order by revenue desc;

-- 6. Revenue Contribution %
SELECT
    customer_segment,
    SUM(annual_bank_revenue) revenue,
    ROUND(100.0 * SUM(annual_bank_revenue)/ SUM(SUM(annual_bank_revenue)) OVER (),2) AS revenue_pct
FROM fintech
GROUP BY customer_segment;

-- 7. Top Revenue City in Each Segment
with city_rev as ( 
select customer_segment, city,sum(annual_bank_revenue) as revenue , row_number() over ( partition by customer_segment order by sum(annual_bank_revenue) desc) as rown
from fintech 
group by customer_segment,city)
select * from city_rev
where rown =  1;

-- 8. Revenue vs Risk Segment
select risk_segment, sum(annual_bank_revenue) as revenue
from fintech
group by risk_segment;

/* Credit Risk Analytics
 9. default Rate */
 select round(100.0*avg(defaulted),2) as default_rate
 from fintech;
 
-- 10. Default Rate by Customer Segment
select customer_segment,round(100.0*avg(defaulted),2) as default_rate
from fintech
group by customer_segment;

-- 11. Default Rate by City
select city, round(100*avg(defaulted),2) as  default_rate
from fintech
group by city;

-- 12. Default Rate by Product Type
select product_type,round(100*avg(defaulted),2) as default_rate
from fintech
group by product_type;

-- 13. Average Credit Score by Risk Segment
select risk_segment,avg(credit_score) 
from fintech 
group by risk_segment ;

-- 14. High-Risk Customers
select customer_id, credit_score, 
debt_to_income_ratio,
emi_to_income_ratio
from fintech
where risk_segment = 'high Risk';
 
-- 15. Previous Defaults Impact
select previous_defaults,round(100*avg(defaulted),2) as default_rate
from fintech 
group by previous_defaults
order by previous_defaults;

-- 16. Credit Utilization Impact
select case
when credit_utilization_pct < 30 then 'low'
when credit_utilization_pct < 70 then 'Medium'
else 'High'
end utilization_band, 
round(100*avg(defaulted),2) as default_rate
from fintech
group by utilization_band;

/* Customer Segmentation Analytics
17 Customer Count by Segment */
select customer_segment,count(customer_id) as customers
from fintech 
group by customer_segment;

-- 18. Average Income by Segment
select * from fintech; 
select customer_segment,avg(monthly_income) 
from fintech 
group by customer_segment;

-- 19. Average Balance by Segment
select customer_segment, avg(account_balance)
from fintech
group by customer_segment;

-- 20. Average Investment Balance by Segment
select customer_segment, avg(investment_balance)
from fintech
group by customer_segment;

-- 21. Premium Customer Profile
select avg(monthly_income), avg(account_balance),avg(credit_score)
from fintech
where customer_segment = 'premium';

-- 22. Digital Usage by Segment
select customer_segment, avg(digital_app_usage_score) 
from fintech 
group by customer_segment;

/*Advanced Analytics */
-- 23. Rank Customers by CLV
select customer_id, customer_lifetime_value, rank()over(order by customer_lifetime_value desc) ranking
from fintech; 

-- 24. Top 5 Customers in Each City
with ranked as ( select *, row_number() over(partition by city order by customer_lifetime_value desc) rown
from fintech)
select * from ranked
where rown <= 5;

-- 25. Revenue Running Total
select customer_id, annual_bank_revenue, sum(annual_bank_revenue) over (order by annual_bank_revenue desc) running_total
from fintech;

-- 26. Revenue Quartiles
select customer_id, annual_bank_revenue, ntile(4) over (order by annual_bank_revenue) as revenue_quartile
from fintech;

-- 27. CLV Above Segment Average
select * from fintech f
where customer_lifetime_value > (
select avg(customer_lifetime_value)
from fintech 
where customer_segment = f.customer_segment);

-- 28. Top Revenue Customer per City
with ranked as (
select *, row_number() over (partition by city order by annual_bank_revenue desc) rown
from fintech )
select * from ranked 
where rown = 1;

-- 29. Risk Ranking
select customer_id,default_probability, dense_rank() over ( order by default_probability desc) risk_rank 
from fintech;

-- 30. Revenue vs Risk Trade-Off 
select risk_segment,
avg(annual_bank_revenue) avg_revenue,
avg(default_probability) avg_risk
from  fintech 
group by risk_segment;

-- 31  Expected Loss Analysis
SELECT
    customer_id,
    loan_amount,
    default_probability,
    ROUND(loan_amount * default_probability, 2) AS expected_loss
FROM fintech
WHERE has_loan = 1
ORDER BY expected_loss DESC;

-- 32 Risk-Adjusted Revenue Analysis

SELECT
    customer_id,
    annual_bank_revenue,
    default_probability,
    ROUND(
        annual_bank_revenue * (1 - default_probability),
        2
    ) AS risk_adjusted_revenue
FROM fintech
ORDER BY risk_adjusted_revenue DESC;

