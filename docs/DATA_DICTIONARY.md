# Data dictionary

## Source CSVs

### customers.csv
- `customer_id`: source-system customer identifier
- `full_name`: fictional customer name
- `country`: customer country
- `signup_date`: account registration date

### accounts.csv
- `account_id`: source-system account identifier
- `customer_id`: owner of the account
- `account_type`: account category
- `opened_date`: account opening date

### stocks.csv
- `symbol`: stock ticker / business key
- `company_name`: issuer name
- `exchange`: listing venue
- `sector`: business sector

### trades.csv
- `trade_id`: unique trade identifier
- `account_id`: account that placed the trade
- `customer_id`: customer who placed the trade
- `symbol`: traded stock ticker
- `side`: BUY or SELL
- `quantity`: number of shares
- `price`: execution price per share
- `commission`: fee charged for the trade
- `executed_at`: execution timestamp
- `status`: EXECUTED or CANCELLED

## Warehouse tables

- `dw.dim_customer`: customer descriptive attributes
- `dw.dim_account`: account descriptive attributes
- `dw.dim_stock`: stock descriptive attributes
- `dw.dim_date`: calendar date attributes
- `dw.fact_trade`: measurable executed trade events and dimension keys

## Measures and interpretation

- `quantity`: number of shares in the trade
- `price`: execution price per share
- `gross_trade_value`: quantity multiplied by price
- `commission`: fee for the trade

A BUY and a SELL are both executed trade events. Gross traded value is a positive activity measure, not cash-flow direction or investment profit.
