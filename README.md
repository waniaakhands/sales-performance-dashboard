# Sales Performance Dashboard

Analysis of Superstore sales (2014–2017) using PostgreSQL and Power BI.

![Dashboard](dashboard.png)

## Questions
1. How are sales and profit changing over time?
2. Which regions and sub-categories lose money?
3. Do high discounts reduce profit?
4. Which customers bring in the most profit?

## Data preparation
Checked 9,994 rows for missing values, invalid dates and amounts,
and duplicates. Removed one duplicate order line.

## Key findings
- From 2014 to 2017, sales rose about 51% and profit about 89%.
- Tables lost money in the East, South and Central regions.
- Order lines discounted above 20% lost about 135K in total.
- The top 10 customers generated about 17.5% of profit.

## Recommendations
- Require approval for discounts above 20%.
- Review Tables pricing and discounting, especially in the East.
- Focus retention efforts on the most profitable customers.

## Limitations
This is a sample dataset. The link between discounts and losses
does not prove that discounts alone caused them.

## Tools
PostgreSQL, SQL, Power BI, DAX

## Data source
Superstore dataset from Kaggle (https://www.kaggle.com/datasets/vivek468/superstore-dataset-final)
