"""Reproducible E-commerce Conversion Funnel Analysis.
Run from the project root: python python/analyze_funnel.py
Requires pandas and numpy. Reads data/clean_event_data.csv and refreshes derived outputs.
"""
from pathlib import Path
import json
import pandas as pd
import numpy as np
ROOT=Path(__file__).resolve().parents[1]
df=pd.read_csv(ROOT/'data'/'clean_event_data.csv',parse_dates=['Timestamp'])
# Session-level stage flags
stage_order=['Browse','Add to Cart','Checkout','Purchase']
wide=(df.assign(flag=1).pivot_table(index=['Session_ID','User_ID'],columns='Event',values='flag',aggfunc='max',fill_value=0).reset_index())
for stage in stage_order:
    if stage not in wide: wide[stage]=0
wide=wide.rename(columns={'Browse':'Browse_Reached','Add to Cart':'Add_to_Cart_Reached','Checkout':'Checkout_Reached','Purchase':'Purchase_Completed'})
counts={k:int(wide[v].sum()) for k,v in zip(stage_order,['Browse_Reached','Add_to_Cart_Reached','Checkout_Reached','Purchase_Completed'])}
transitions=[]
for i in range(1,4):
    prev=counts[stage_order[i-1]]; nxt=counts[stage_order[i]]
    transitions.append({'transition':f'{stage_order[i-1]} -> {stage_order[i]}','from_sessions':prev,'to_sessions':nxt,'conversion_rate':nxt/prev if prev else None,'dropoff_sessions':prev-nxt,'dropoff_rate':(prev-nxt)/prev if prev else None})
purchases=df[df.Event.eq('Purchase')]
summary={'rows':len(df),'sessions':df.Session_ID.nunique(),'users':df.User_ID.nunique(),'stage_counts':counts,'transitions':transitions,'overall_conversion':counts['Purchase']/counts['Browse'],'total_revenue':float(purchases.Revenue.sum()),'average_purchase_revenue':float(purchases.Revenue.mean()),'currency':'unspecified dataset units'}
(ROOT/'data'/'python_analysis_summary.json').write_text(json.dumps(summary,indent=2))
print(json.dumps(summary,indent=2))
