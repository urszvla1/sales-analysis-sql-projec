import pandas as pd
import chardet as cd

with open("supermarket_sales.csv", "rb") as f:
    f_encoding = cd.detect(f.read())['encoding']

sales_df=pd.read_csv("supermarket_sales.csv", sep=";", encoding=f_encoding)
#Alternatywa: sales_df = pd.read_csv("supermarket_sales.csv", sep=";", encoding="cp1250")

#Usunięcie wiersza row

sales_df.drop('Row ID', axis=1, inplace=True)


#Zamiana nazw kolumn na takie bez spacji 
sales_df.columns = (
    sales_df.columns.str.strip().str.lower().str.replace(' ', '_').str.replace('-', '_')
)


#Zamiana daty na wybrany format, dayfirst=True → przydatne, gdy daty są w formacie DD.MM.YYYY
#.dt.date zwraca tylko datę, bez godziny
for col in sales_df[["order_date", "ship_date"]]:
    sales_df[col] = pd.to_datetime(sales_df[col], dayfirst=True).dt.date

#Zamiana kolumn na właściwy format
sales_df['order_date'] = pd.to_datetime(sales_df['order_date'])
sales_df['ship_date'] = pd.to_datetime(sales_df['ship_date'])
sales_df['sales'] = pd.to_numeric(sales_df['sales'], errors='coerce')
sales_df['postal_code'] = sales_df['postal_code'].astype('Int64')

col_num = sales_df.shape[0]
for col, val in sales_df.isna().sum().items():
    percent = (val / col_num) * 100
    if val / col_num > 0.05:
        print(f"Kolumna: {col} | NaN {val} | % Nan: {percent:.2f}%")

#Wychodzi nam, że musimy usunąć Sales - której jest ważną dla nas kolumną. Żeby nie zaciemniać danych
#wczytamy do SQLa NaN jako NULL

#Usuwanie innych pustych wierszy, np. Postcode
for col, val in sales_df.isna().sum().items():
    if val > 0 and col != 'sales':
        sales_df=sales_df.dropna(subset=[col])

#Usuwanie znaków poza ASCII
sales_df = sales_df.replace(r"[^A-Za-z0-9,.\-!?@#$% ]", "", regex=True)

sales_df.to_csv("supermarket_sales_clean.csv", index=False)

#Mamy nasz plik oczyszczony, czas przenieść go do Postgresa. Podzielimy plik tak, żeby mieć kilka tabel - Orders, Customers i 
