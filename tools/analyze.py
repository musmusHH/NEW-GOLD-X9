import pandas as pd, numpy as np, json, datetime as dt

CSV='/tmp/arena-coding-uploads/GoldX9_Backtest_XAUUSDr_trades.csv'
df=pd.read_csv(CSV, sep=';')
df.columns=[c.strip() for c in df.columns]
df['open_time']=pd.to_datetime(df['open_time'])
df['close_time']=pd.to_datetime(df['close_time'])
df=df.sort_values('close_time').reset_index(drop=True)
df['cum']=df['net'].cumsum()
df['peak']=df['cum'].cummax()
df['dd']=df['cum']-df['peak']
df['equity']=200.0+df['cum']
df['peak_eq']=df['equity'].cummax()
df['dd_pct']=-(df['peak_eq']-df['equity'])/df['peak_eq']*100

n=len(df)
net=float(df.net.sum()); gp=float(df.loc[df.net>0,'net'].sum()); gl=float(-df.loc[df.net<0,'net'].sum())
wins=int((df.net>0).sum()); losses=int((df.net<0).sum())
wr=wins/n*100
avg_w=float(df.loc[df.net>0,'net'].mean()); avg_l=float(-df.loc[df.net<0,'net'].mean())
payoff=avg_w/avg_l
pf=gp/gl
exp=net/n
be_wr=avg_l/(avg_l+avg_w)*100

i_dd=int(df.dd.idxmin()); max_dd=float(-df.dd.min())
peak_i=int(df.cum.iloc[:i_dd+1].idxmax()) if i_dd>0 else 0
rec_i=None
for j in range(i_dd+1,n):
    if df.cum.iloc[j]>=df.cum.iloc[peak_i]: rec_i=j; break
max_dd_pct=float(-df.dd_pct.min())

# streaks
streak_w=streak_l=0; cur_w=cur_l=0; mx_w=mx_l=0
for v in df.net:
    if v>0: cur_w+=1; cur_l=0
    else: cur_l+=1; cur_w=0
    mx_w=max(mx_w,cur_w); mx_l=max(mx_l,cur_l)

# per strategy
strat=[]
for s,g in df.groupby('strategy'):
    c=g.net.cumsum(); dd=float(-(c-c.cummax()).min())
    gp_s=g.loc[g.net>0,'net'].sum(); gl_s=-g.loc[g.net<0,'net'].sum()
    strat.append(dict(name=s,trades=int(len(g)),net=float(g.net.sum()),wr=float((g.net>0).mean()*100),
                      pf=float(gp_s/gl_s) if gl_s>0 else None, dd=dd,
                      worst=float(g.net.min()), best=float(g.net.max()),
                      avg_win=float(g.loc[g.net>0,'net'].mean()) if (g.net>0).any() else 0.0,
                      avg_loss=float(-g.loc[g.net<0,'net'].mean()) if (g.net<0).any() else 0.0))
strat.sort(key=lambda r:-r['net'])

# hourly
df['hour']=df.close_time.dt.hour; df['dow']=df.close_time.dt.dayofweek
hourly=[dict(hour=int(h),trades=int(len(g)),net=float(g.net.sum()),wr=float((g.net>0).mean()*100)) for h,g in df.groupby('hour')]
dow_names=['Mon','Tue','Wed','Thu','Fri','Sat','Sun']
daily_names_ar=['الاثنين','الثلاثاء','الأربعاء','الخميس','الجمعة','السبت','الأحد']
dow=[dict(d=int(d),trades=int(len(g)),net=float(g.net.sum()),wr=float((g.net>0).mean()*100)) for d,g in df.groupby('dow')]

# monthly
df['ym']=df.close_time.dt.to_period('M')
monthly=[]
for ym,g in df.groupby('ym'):
    monthly.append(dict(ym=str(ym),trades=int(len(g)),net=float(g.net.sum()),wr=float((g.net>0).mean()*100)))
monthly.sort(key=lambda r:r['ym'])

# losses histogram
loss_vals=df.loc[df.net<0,'net'].values
bins=[0,2,5,10,14,16,20,25,100]
hist=np.histogram(-loss_vals,bins=bins)[0].tolist()
over_cap=int((df.net< -14.6).sum())

# durations
dur=df['duration_min'].values/60.0
dur_stats=dict(avg=float(np.mean(dur)),median=float(np.median(dur)),p90=float(np.percentile(dur,90)),
               mx=float(np.max(dur)),zero=int((dur<0.02).sum()))

# rolling expectancy (50)
roll=df.net.rolling(50).mean().dropna()

# concentration
srt=df.net.sort_values(ascending=False).values
top1=float(srt[0]); top5=float(srt[:5].sum()); top10=float(srt[:10].sum())

# bootstrap max DD + monthly blocks
rng=np.random.default_rng(7)
mdd=[]; 
arr=df.net.values
for _ in range(2000):
    s=rng.permutation(arr); c=np.cumsum(s); mdd.append(float(-(c-np.maximum.accumulate(c)).min()))
mdd=np.array(mdd)
# monthly bootstrap (blocks of 170 trades ~ a month)
blocks=[]
for _ in range(2000):
    idx=rng.integers(0,n-170)
    blocks.append(float(arr[idx:idx+170].sum()))
blocks=np.array(blocks)

# first-year risk: what if DD happened at start
dd_at_200=max_dd/200*100

metrics=dict(
  n=n, net=net, gp=gp, gl=gl, pf=pf, wins=wins, losses=losses, wr=wr,
  avg_win=avg_w, avg_loss=avg_l, payoff=payoff, expectancy=exp, be_wr=be_wr,
  max_dd=max_dd, max_dd_pct=max_dd_pct, dd_peak_date=str(df.close_time.iloc[peak_i]),
  dd_trough_date=str(df.close_time.iloc[i_dd]), recover_date=(str(df.close_time.iloc[rec_i]) if rec_i else None),
  recovery_factor=net/max_dd, max_streak_w=mx_w, max_streak_l=mx_l,
  largest_win=float(df.net.max()), largest_loss=float(df.net.min()),
  avg_hold_min=float(df.duration_min.mean()), total_lots=float(df.lots.sum()),
  start=200.0, final=200.0+net, ret_pct=net/200*100,
  first=str(df.close_time.iloc[0]), last=str(df.close_time.iloc[-1]),
  days=int(df.close_time.dt.date.nunique()),
  trades_per_day=n/max(1,df.close_time.dt.date.nunique()),
  long_n=int((df.direction=='BUY').sum()), short_n=int((df.direction=='SELL').sum()),
  long_wr=float((df[df.direction=='BUY'].net>0).mean()*100), short_wr=float((df[df.direction=='SELL'].net>0).mean()*100),
  per_trade_sd=float(df.net.std()),
  sharpe_per_trade=float(df.net.mean()/df.net.std()),
  t_stat=float(df.net.mean()/df.net.std()*np.sqrt(n)),
  loss_buckets=dict(bins=bins[1:],counts=hist), losses_over_cap=over_cap,
  dur=dur_stats, top1=top1, top5=top5, top10=top10,
  net_wo_top1=net-top1, net_wo_top5=net-top5, net_wo_top10=net-top10,
  mc_dd_median=float(np.median(mdd)), mc_dd_p95=float(np.percentile(mdd,95)), mc_dd_p99=float(np.percentile(mdd,99)),
  mc_dd_worse_than_actual=float((mdd>max_dd).mean()*100),
  monthly_block_median=float(np.median(blocks)), monthly_block_p5=float(np.percentile(blocks,5)),
  monthly_block_p95=float(np.percentile(blocks,95)), monthly_loss_prob=float((blocks<0).mean()*100),
  dd_at_start_pct=dd_at_200,
  losing_months=int(sum(1 for m in monthly if m['net']<0)),
  best_month=max(monthly,key=lambda m:m['net']), worst_month=min(monthly,key=lambda m:m['net']),
  monthly=monthly, strat=strat, hourly=hourly, dow=dow,
)

# save series for charts
out=dict(metrics=metrics)
np.save('/home/user/NEW-GOLD-X9/build/series.npy', df[['cum','equity','dd','dd_pct','peak_eq']].values)
df.to_pickle('/home/user/NEW-GOLD-X9/build/trades.pkl')
def clean(o):
    if isinstance(o, dict): return {k: clean(v) for k, v in o.items()}
    if isinstance(o, (list, tuple)): return [clean(v) for v in o]
    if isinstance(o, (np.integer,)): return int(o)
    if isinstance(o, (np.floating,)): return float(o)
    if isinstance(o, (np.bool_,)): return bool(o)
    if isinstance(o, np.ndarray): return [clean(v) for v in o.tolist()]
    return o
json.dump(clean(metrics), open('/home/user/NEW-GOLD-X9/build/metrics.json','w'), indent=1)

print(f"trades={n} net={net:.2f} PF={pf:.3f} WR={wr:.1f}% avgW={avg_w:.2f} avgL={avg_l:.2f} payoff={payoff:.2f} BE={be_wr:.1f}%")
print(f"maxDD=${max_dd:.2f} ({max_dd_pct:.2f}%) {metrics['dd_trough_date']}  recover={metrics['recover_date']}")
print(f"MC DD median={metrics['mc_dd_median']:.0f} p95={metrics['mc_dd_p95']:.0f} p99={metrics['mc_dd_p99']:.0f} worse%={metrics['mc_dd_worse_than_actual']:.0f}")
print(f"monthly block median={metrics['monthly_block_median']:.0f} p5={metrics['monthly_block_p5']:.0f} lossprob={metrics['monthly_loss_prob']:.0f}%")
print(f"t-stat={metrics['t_stat']:.2f} sharpe/trade={metrics['sharpe_per_trade']:.3f} sd={metrics['per_trade_sd']:.2f}")
print(f"losses over cap: {over_cap}  largest loss {df.net.min():.2f}  dur avg {dur_stats['avg']:.2f}h")
print("strat:", [(s['name'],round(s['net'],1),s['trades'],round(s['wr'],1),round(s['pf'],2)) for s in strat])
print("monthly:", [(m['ym'],round(m['net'],1)) for m in monthly])
