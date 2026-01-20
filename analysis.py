import pandas as pd
df= pd.read_csv("customer_shopping_behavior.csv")
print(df.head())
print(df.shape)
print(df.info())
print(df.describe(include='all'))

#check missinng values
print(df.isnull().sum())    

#imputing the review ratring column with thw median of their respective "category" and not just the values of the reviews
df['Review Rating'] = df.groupby('Category')['Review Rating'].transform(lambda x: x.fillna(x.median()))
print(df.isnull().sum())    

#convert the column names to snakecases to make the accessing more easire
df.columns= df.columns.str.lower()
df.columns=df.columns.str.replace(' ','_')
df=df.rename(columns={'purchase_amount_(usd)':'purchase_amount'})
print(df.columns)

#feature engineering : transforming the raw data-columns (creating, modifying or selecting)into meaningful features that help the model perform better
#create a column age_groups=> group the age into 4 categories

labels= ['Young Adult','Adult','Middle Aged','Senior']
df['age_group'] = pd.qcut(df['age'], q=4, labels = labels)
print(df[['age','age_group']].head())

#purchase_frequency_days column creation
frequency_mapping = {
    'Fortnightly': 14,
    'Weekly': 7,
    'Monthly':30,
    'Quarterly': 90,
    'Bi-Weekly':14,
    'Annualy': 365,
    'Every 3 Months':90
}
df['purchase_frequency_days'] = df['frequency_of_purchases'].map(frequency_mapping)
print(df[['purchase_frequency_days','frequency_of_purchases']].head(10))

print(df[['discount_applied','promo_code_used']].head(10))

print((df['discount_applied'] == df['promo_code_used']).all())
#since discount_applied and promo_code_used are of same values/information, we drop either of the column
df= df.drop('promo_code_used',axis=1)
print(df.columns)

#connect to postgresql and store the cleaned data into a new table
from sqlalchemy import create_engine
username = "postgres"
password= "maya2005"
host= "localhost"
port= "5432"
database = "customer_behaviour"

engine = create_engine(f"postgresql+psycopg2://{username}:{password}@{host}:{port}/{database}")

#load dataframe into postgresql
table_name="customer"
df.to_sql(table_name, engine, if_exists='replace', index=False)
print(f"Dataframe loaded into table {table_name} in database {database}.")
